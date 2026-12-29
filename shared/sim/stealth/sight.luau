--!strict
-- Sight cones, blockers, soft cover and light (B117, spec 3.22).

local tune = require("../../core/tune")
local tuning = require("../../data/tuning")
local stats = require("../../system/stats")

export type TileTest = (tx: number, tz: number) -> boolean
export type Field = {
	blocks: TileTest,
	cover: TileTest?,
	steam: TileTest?,
	lights: { { x: number, z: number } },
	dark: boolean,
}
export type Body = { x: number, z: number, fx: number, fz: number, y: number?, gait: string? }

local sight = {}
local function n(k: string): number
	return tune.number(tuning, k)
end
local COS_HALF = math.cos(math.rad(n("sight_cone") / 2))
local CLOSE, COVER, LIGHT = n("sight_close"), n("sight_cover"), n("light_radius")

function sight.field(blocks: TileTest): Field
	return { blocks = blocks, lights = {}, dark = false }
end

function sight.factor(perception: number): number
	return math.clamp(1 + n("sight_per_perception") * perception, 0.75, 1.25)
end

function sight.range(factor: number, dark: boolean, alert: boolean): number
	local base = if dark then n("sight_dark") else n("sight_day")
	return math.min(n("sight_cap"), base * factor + (if alert then n("sight_alert_bonus") else 0))
end

-- Recomputes an observer's Perception and cached factor (B132, D61, D62).
-- Call only when PERCEPTION, Observation or the definition changes.
function sight.observe(f: any, observation: number?)
	local creature = f.person == false
	f.observation = if creature then 1 else math.max(1, observation or 1)
	f.perception = stats.perception(f.stats, f.observation, creature)
	f.factor = sight.factor(f.perception)
end

-- Band word shown on the compact creature card (spec 4.4).
function sight.band(per: number): string
	if per >= 9 then
		return "Keen"
	elseif per >= 7 then
		return "Sharp"
	elseif per >= 5 then
		return "Ordinary"
	end
	return "Dull"
end

-- Grid traversal. A line through the shared corner of two blocking tiles is blocked.
function sight.crosses(test: TileTest, ax: number, az: number, bx: number, bz: number, ends: boolean): boolean
	local x, z, ex, ez = math.floor(ax), math.floor(az), math.floor(bx), math.floor(bz)
	if ends and (test(x, z) or test(ex, ez)) then
		return true
	end
	local dx, dz = bx - ax, bz - az
	local sx, sz = if dx > 0 then 1 else -1, if dz > 0 then 1 else -1
	local tdx = if dx ~= 0 then math.abs(1 / dx) else math.huge
	local tdz = if dz ~= 0 then math.abs(1 / dz) else math.huge
	local tmx = if dx ~= 0 then (if dx > 0 then x + 1 - ax else ax - x) * tdx else math.huge
	local tmz = if dz ~= 0 then (if dz > 0 then z + 1 - az else az - z) * tdz else math.huge
	local guard = 0
	while (x ~= ex or z ~= ez) and guard < 256 do
		guard += 1
		if math.abs(tmx - tmz) < 1e-9 then
			if test(x + sx, z) and test(x, z + sz) then
				return true
			end
			if ends and (test(x + sx, z) or test(x, z + sz)) then
				return true
			end
			x += sx
			z += sz
			tmx += tdx
			tmz += tdz
		elseif tmx < tmz then
			x += sx
			tmx += tdx
		else
			z += sz
			tmz += tdz
		end
		if (x ~= ex or z ~= ez) and test(x, z) then
			return true
		end
	end
	return false
end

function sight.clear(f: Field, ax: number, az: number, bx: number, bz: number): boolean
	if f.steam and sight.crosses(f.steam, ax, az, bx, bz, true) then
		return false
	end
	return not sight.crosses(f.blocks, ax, az, bx, bz, false)
end

function sight.lit(f: Field, x: number, z: number): boolean
	for _, l in f.lights do
		if
			(l.x - x) ^ 2 + (l.z - z) ^ 2 <= LIGHT * LIGHT
			and not sight.crosses(f.blocks, l.x, l.z, x, z, false)
		then
			return true
		end
	end
	return false
end

-- Returns whether the observer sees the target, the distance and the range used.
function sight.sees(f: Field, o: Body, t: Body, factor: number, alert: boolean): (boolean, number, number)
	local dx, dz = t.x - o.x, t.z - o.z
	local d = math.sqrt(dx * dx + dz * dz)
	local range = sight.range(factor, f.dark, alert)
	if math.abs((o.y or 0) - (t.y or 0)) > 2 or d > sight.range(factor, false, alert) then
		return false, d, range
	end
	if f.dark and sight.lit(f, t.x, t.z) then
		range = sight.range(factor, false, alert)
	end
	if d > range then
		return false, d, range
	end
	local quiet = t.gait == "sneak" or t.gait == "still"
	if quiet and d > COVER and f.cover and f.cover(math.floor(t.x), math.floor(t.z)) then
		return false, d, range
	end
	local dot = if d > 1e-6 then (o.fx * dx + o.fz * dz) / d else 1
	if dot < COS_HALF - 1e-9 then
		if d > CLOSE or (quiet and dot <= -COS_HALF + 1e-9) then
			return false, d, range
		end
	end
	return sight.clear(f, o.x, o.z, t.x, t.z), d, range
end

return sight
