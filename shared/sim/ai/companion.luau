--!strict
-- Stances and companion AI (B033, spec 3.8). Priority: revive, protect, current order, target, attack, return.

local tune = require("../../core/tune")
local tuning = require("../../data/tuning")
local movement = require("../movement")
local actions = require("../combat/actions")
local targeting = require("./targeting")

local companion = {}

companion.STANCES = { "Balanced", "Guard", "Keep distance", "Hold", "Passive" }
local LEASH = tune.number(tuning, "chase_leash")
local KEEP = tune.number(tuning, "keep_distance")

function companion.validStance(s: string): boolean
	return table.find(companion.STANCES, s) ~= nil
end

local function engaged(_arena: any): (any) -> boolean
	return function(o)
		return o.meter ~= nil and (o.meter.state == "Alerted" or o.meter.state == "Searching")
	end
end

-- Closes in and attacks with a rolled strike.
function companion.engage(arena: any, f: any, t: any, dt: number, mayMove: boolean, guard: boolean?)
	if targeting.inReach(arena, f, t) then
		movement.stop(f.mover)
		actions.face(f, t.mover.x, t.mover.z)
		if (guard or f.stance == "Guard") and t.act and t.act.target == f.id and not f.act then
			f.blocking = true
			return
		end
		f.blocking = false
		actions.strike(arena, f, t, false, false)
	elseif mayMove then
		f.blocking = false
		targeting.moveTo(arena, f, t.mover.x, t.mover.z, dt)
	else
		f.mover.moving = false
	end
end

function companion.reviveAlly(arena: any, f: any, ally: any, dt: number)
	if actions.dist(f, ally) <= 1.4 then
		actions.revive(f, ally)
	else
		targeting.moveTo(arena, f, ally.mover.x, ally.mover.z, dt)
	end
end

local function downedAlly(arena: any, f: any): any
	for _, o in arena.list do
		if o.side == f.side and o.state == "down" and actions.dist(f, o) <= LEASH then
			local taken = false
			for _, h in arena.list do
				if
					h ~= f
					and h.side == f.side
					and h.state == "up"
					and ((h.act and h.act.kind == "revive" and h.act.target == o.id) or h.helping == o.id)
				then
					taken = true
				end
			end
			if not taken then
				return o
			end
		end
	end
	return nil
end

companion.downedAlly = downedAlly

-- Automatic behaviour in combat. Returns false when the fighter has nothing to do.
function companion.step(arena: any, f: any, leader: any, dt: number): boolean
	if f.act then
		f.mover.moving = false
		return true
	end
	f.helping = nil
	local ally = if f.stance ~= "Hold" then downedAlly(arena, f) else nil
	if ally then
		f.helping = ally.id
		companion.reviveAlly(arena, f, ally, dt)
		return true
	end
	local filter = engaged(arena)
	if f.stance == "Passive" then
		return false
	elseif f.stance == "Hold" then
		local t = targeting.nearest(arena, f, f.mover.x, f.mover.z, actions.range(f.weapon), filter)
		if t then
			companion.engage(arena, f, t, dt, false)
		end
		return true
	end
	local anchor = if leader and leader.state == "up" then leader else f
	local radius = if f.stance == "Guard" then LEASH / 2 else LEASH
	local t = targeting.nearest(
		arena,
		f,
		anchor.mover.x,
		anchor.mover.z,
		radius + (if f.weapon.ranged then 2 else 0),
		filter
	)
	if not t then
		f.blocking = false
		return false
	end
	if f.stance == "Keep distance" then
		local close = targeting.nearest(arena, f, f.mover.x, f.mover.z, KEEP, function(o)
			return filter(o) and not o.weapon.ranged
		end)
		if close and (f.weapon.ranged or f.cooldown > 0.3) then
			local d = math.max(actions.dist(f, close), 0.1)
			local ux, uz = (f.mover.x - close.mover.x) / d, (f.mover.z - close.mover.z) / d
			movement.steer(f.mover, arena.terrain, ux, uz, movement.speed(f.mover, arena.terrain), dt)
			return true
		end
	end
	companion.engage(arena, f, t, dt, true)
	return true
end

return companion
