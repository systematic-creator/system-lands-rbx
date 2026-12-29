--!strict
-- Target choice and approach movement shared by companion and enemy AI (B033).

local movement = require("../movement")
local sight = require("../stealth/sight")
local formula = require("../combat/formula")
local actions = require("../combat/actions")

local targeting = {}

function targeting.nearest(
	arena: any,
	f: any,
	cx: number,
	cz: number,
	radius: number,
	filter: ((any) -> boolean)?
): any
	local best, bestD = nil, radius
	for _, o in arena.list do
		if actions.canTarget(f, o) and not o.hidden and (not filter or filter(o)) then
			local d = movement.distance(cx, cz, o.mover.x, o.mover.z)
			if d <= bestD then
				best, bestD = o, d
			end
		end
	end
	return best
end

-- Assisted targeting for direct control: nearest foe in front, else the nearest in reach.
function targeting.assist(arena: any, f: any, arc: number): any
	local reach = actions.range(f.weapon) + 1
	local front = targeting.nearest(arena, f, f.mover.x, f.mover.z, reach, function(o)
		return formula.inArc(
			f.mover.facingX,
			f.mover.facingZ,
			o.mover.x - f.mover.x,
			o.mover.z - f.mover.z,
			arc
		)
	end)
	return front or targeting.nearest(arena, f, f.mover.x, f.mover.z, reach)
end

function targeting.inReach(arena: any, f: any, t: any, w: any?): boolean
	local weapon = w or f.weapon
	if actions.dist(f, t) > actions.range(weapon) - 0.1 then
		return false
	end
	return not weapon.ranged
		or not sight.crosses(arena.field.blocks, f.mover.x, f.mover.z, t.mover.x, t.mover.z, false)
end

-- Walks toward a point, steering directly when clear and pathing otherwise.
function targeting.moveTo(arena: any, f: any, x: number, z: number, dt: number, mult: number?)
	local m = f.mover
	local d = movement.distance(m.x, m.z, x, z)
	if d < 0.05 then
		m.moving = false
		return
	end
	local speed = math.min(movement.speed(m, arena.terrain) * (mult or 1), d / dt)
	if movement.lineClear(arena.terrain, m.x, m.z, x, z) then
		m.path = {}
		m.pathIndex = 1
		movement.steer(m, arena.terrain, (x - m.x) / d, (z - m.z) / d, speed, dt)
		return
	end
	f.repath = (f.repath or 0) - dt
	if f.repath <= 0 or (not movement.hasPath(m) and f.repath < 0.5 and not f.noPath) then
		f.repath = 1
		local path = arena.pather(m.x, m.z, x, z)
		f.noPath = path == nil
		movement.setPath(m, path or {})
	end
	movement.followPath(m, speed, dt)
end

return targeting
