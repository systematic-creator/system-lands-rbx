--!strict
-- Movement noise, hearing and distraction (B120, spec 3.22).

local data = require("../../data/actions")
local stats = require("../../system/stats")
local movement = require("../movement")
local sight = require("./sight")
local notice = require("./notice")

local noise = {}
local N = data.noise
local D = data.distract

function noise.sneakRadius(stealth: number?, kAgi: number, kDex: number, perk: number?): number
	local r = N.sneak - N.perStealth * (math.max(1, stealth or 1) - 1) - N.perStat * (0.7 * kAgi + 0.3 * kDex)
	return math.max(N.floor, r - (perk or 0))
end

-- Radius in tiles for one mover. `sneak` overrides the computed sneak radius.
function noise.radius(gait: string, onRoad: boolean, inCover: boolean, heavy: boolean, sneak: number?): number
	local r
	if gait == "sneak" then
		r = sneak or N.sneak
	elseif gait == "walk" or gait == "sprint" then
		r = N[gait] + (if onRoad and not inCover then N.terrain else -N.terrain)
	else
		return 0
	end
	return r + (if heavy then N.heavy else 0)
end

function noise.of(arena: any, f: any, gait: string): number
	local m = f.mover
	local tx, tz = math.floor(m.x), math.floor(m.z)
	local cover = arena.field.cover ~= nil and arena.field.cover(tx, tz)
	local sneak = f.sneakNoise
		or noise.sneakRadius(f.stealth, stats.kOf(f.stats, "AGILITY"), stats.kOf(f.stats, "DEX"), f.noisePerk)
	return noise.radius(gait, arena.terrain(tx, tz) == "ROAD_OPEN", cover, m.loadMult < 1, sneak)
end

-- Heard in all directions; half radius through a solid blocker.
function noise.hears(arena: any, e: any, x: number, z: number, radius: number): boolean
	if radius <= 0 then
		return false
	end
	local r = radius * (e.hearing or 1)
	local d = movement.distance(e.mover.x, e.mover.z, x, z)
	if d > r then
		return false
	end
	return d <= r / 2 or not sight.crosses(arena.field.blocks, e.mover.x, e.mover.z, x, z, false)
end

-- Loudest footstep `e` hears: fill per second and the mover.
function noise.listen(arena: any, e: any, gaitOf: (any) -> string): (number, any)
	local best, who = 0, nil
	for _, o in arena.list do
		if o.side == "party" and o.state == "up" and o.mover.moving then
			local gait = gaitOf(o)
			local fill = N.fill[gait] or 0
			if fill > best and noise.hears(arena, e, o.mover.x, o.mover.z, noise.of(arena, o, gait)) then
				best, who = fill, o
			end
		end
	end
	return best, who
end

local function listeners(arena: any, x: number, z: number, radius: number, except: any?): { any }
	local out = {}
	for _, e in arena.list do
		if
			e ~= except
			and e.side == "foe"
			and e.hostile
			and not e.lurk
			and e.state == "up"
			and not notice.alert(e.meter)
			and noise.hears(arena, e, x, z, radius)
		then
			table.insert(out, e)
		end
	end
	table.sort(out, function(a, b)
		return movement.distance(a.mover.x, a.mover.z, x, z) < movement.distance(b.mover.x, b.mover.z, x, z)
	end)
	return out
end

-- How many of a group walk over to a noise.
function noise.investigators(count: number): number
	return if count >= 3 then 2 else math.min(count, 1)
end

-- A sudden noise. One of a pair or two of a larger group investigate; the rest turn to watch.
function noise.burst(arena: any, x: number, z: number, radius: number, except: any?): number
	local list = listeners(arena, x, z, radius, except)
	local go = noise.investigators(#list)
	for i, e in list do
		if e.meter.value < D.meter or e.meter.state == "Investigating" then
			if i <= go then
				notice.investigate(e.meter, D.meter, x, z)
			else
				e.meter.value = math.max(e.meter.value, D.meter - 1)
				e.meter.state, e.meter.timer, e.meter.quiet, e.meter.looking = "Suspicious", 0, 0, nil
				e.meter.x, e.meter.z = x, z
			end
		end
	end
	return #list
end

-- Where a pebble lands: clamped to the throw range.
function noise.landing(f: any, x: number, z: number): (number, number)
	local d = movement.distance(f.mover.x, f.mover.z, x, z)
	if d <= D.range then
		return x, z
	end
	return f.mover.x + (x - f.mover.x) / d * D.range, f.mover.z + (z - f.mover.z) / d * D.range
end

function noise.canDistract(arena: any, f: any): string?
	if f.carrying then
		return "Set them down first"
	elseif f.state ~= "up" or f.act then
		return "Not ready"
	elseif (arena.stealth.distractCd or 0) > 0 then
		return string.format("Distract ready in %d s", math.ceil(arena.stealth.distractCd))
	end
	return nil
end

function noise.distract(arena: any, f: any, x: number, z: number): (boolean, string?)
	local why = noise.canDistract(arena, f)
	if why then
		return false, why
	end
	local lx, lz = noise.landing(f, x, z)
	arena.stealth.distractCd = D.cooldown
	movement.stop(f.mover)
	f.blocking = false
	f.act = { kind = "distract", x = lx, z = lz, left = D.seconds, total = D.seconds }
	return true, nil
end

function noise.land(arena: any, f: any, act: any): number
	local heard = noise.burst(arena, act.x, act.z, D.radius)
	arena.stealth.ring = { x = act.x, z = act.z, r = D.radius, left = 1.5 }
	if heard > 0 then
		table.insert(arena.stealth.out, { type = "Distracted", id = f.id })
	end
	return heard
end

return noise
