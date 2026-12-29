--!strict
-- Movement on the tile grid (B008, spec 3.3). Positions are in tiles; tile (i, j) spans [i, i+1) x [j, j+1).

local tune = require("../core/tune")
local tuning = require("../data/tuning")

export type Point = { x: number, z: number }
export type Terrain = (tx: number, tz: number) -> string
export type Pather = (fromX: number, fromZ: number, toX: number, toZ: number) -> { Point }?

export type Mover = {
	x: number,
	z: number,
	facingX: number,
	facingZ: number,
	path: { Point },
	pathIndex: number,
	moving: boolean,
	sprinting: boolean,
	sneaking: boolean,
	agiMult: number,
	fatigueMult: number,
	loadMult: number,
	woundMult: number,
	canSprint: boolean,
	carrying: boolean?, -- B133
}

local movement = {}

local WALK = tune.number(tuning, "walk_tiles_per_second")
local SPRINT = tune.number(tuning, "sprint_multiplier")
local SNEAK = tune.number(tuning, "sneak_multiplier")
local OFFROAD = tune.number(tuning, "offroad_cost")

movement.COST =
	table.freeze({ ROAD_OPEN = 1, OPEN_GROUND = OFFROAD, FORD_OPEN = OFFROAD }) :: { [string]: number }

function movement.isTraversable(kind: string): boolean
	return movement.COST[kind] ~= nil
end

function movement.cost(kind: string): number
	return movement.COST[kind] or math.huge
end

function movement.new(x: number, z: number): Mover
	return {
		x = x,
		z = z,
		facingX = 0,
		facingZ = -1,
		path = {},
		pathIndex = 1,
		moving = false,
		sprinting = false,
		sneaking = false,
		agiMult = 1,
		fatigueMult = 1,
		loadMult = 1,
		woundMult = 1,
		canSprint = true,
	}
end

function movement.distance(ax: number, az: number, bx: number, bz: number): number
	local dx, dz = bx - ax, bz - az
	return math.sqrt(dx * dx + dz * dz)
end

-- Speed before terrain: AGI x Fatigue x load x wound, with sprint or sneak.
function movement.baseSpeed(m: Mover): number
	if m.carrying then
		-- Carrying: 1.5 tiles/s before terrain, load and wound. No sprint.
		return WALK * SNEAK * m.loadMult * m.woundMult
	end
	local gait = 1
	if m.sneaking then
		gait = SNEAK
	elseif m.sprinting and m.canSprint then
		gait = SPRINT
	end
	return WALK * gait * m.agiMult * m.fatigueMult * m.loadMult * m.woundMult
end

function movement.speed(m: Mover, terrain: Terrain): number
	local cost = movement.COST[terrain(math.floor(m.x), math.floor(m.z))] or 1
	return movement.baseSpeed(m) / cost
end

-- A group moves at its slowest member's speed.
function movement.groupSpeed(members: { Mover }, terrain: Terrain): number
	local slowest = math.huge
	for _, m in members do
		slowest = math.min(slowest, movement.speed(m, terrain))
	end
	return if slowest == math.huge then 0 else slowest
end

function movement.walkable(terrain: Terrain, x: number, z: number): boolean
	return movement.isTraversable(terrain(math.floor(x), math.floor(z)))
end

-- True when a straight segment stays on walkable tiles and cuts no blocked corner.
function movement.lineClear(terrain: Terrain, ax: number, az: number, bx: number, bz: number): boolean
	local dist = movement.distance(ax, az, bx, bz)
	local n = math.max(1, math.ceil(dist / 0.2))
	local px, pz = math.floor(ax), math.floor(az)
	for i = 1, n do
		local f = i / n
		local tx, tz = math.floor(ax + (bx - ax) * f), math.floor(az + (bz - az) * f)
		if tx ~= px or tz ~= pz then
			if not movement.isTraversable(terrain(tx, tz)) then
				return false
			end
			if
				tx ~= px
				and tz ~= pz
				and (
					not movement.isTraversable(terrain(tx, pz)) or not movement.isTraversable(terrain(px, tz))
				)
			then
				return false
			end
			px, pz = tx, tz
		end
	end
	return true
end

-- Straight-line pather used until grid A* (B025) is installed.
function movement.directPather(terrain: Terrain): Pather
	return function(ax, az, bx, bz)
		if movement.walkable(terrain, bx, bz) and movement.lineClear(terrain, ax, az, bx, bz) then
			return { { x = bx, z = bz } }
		end
		return nil
	end
end

function movement.setPath(m: Mover, path: { Point })
	m.path = path
	m.pathIndex = 1
end

function movement.stop(m: Mover)
	m.path = {}
	m.pathIndex = 1
	m.moving = false
end

function movement.hasPath(m: Mover): boolean
	return m.pathIndex <= #m.path
end

-- Moves along the path. Returns the distance covered.
function movement.followPath(m: Mover, speed: number, dt: number): number
	local budget = speed * dt
	local covered = 0
	while budget > 1e-9 and m.pathIndex <= #m.path do
		local target = m.path[m.pathIndex]
		local dx, dz = target.x - m.x, target.z - m.z
		local dist = math.sqrt(dx * dx + dz * dz)
		if dist > 1e-6 then
			m.facingX, m.facingZ = dx / dist, dz / dist
		end
		if dist <= budget then
			m.x, m.z = target.x, target.z
			m.pathIndex += 1
			budget -= dist
			covered += dist
		else
			m.x += dx / dist * budget
			m.z += dz / dist * budget
			covered += budget
			budget = 0
		end
	end
	m.moving = covered > 0
	if m.pathIndex > #m.path then
		m.path = {}
		m.pathIndex = 1
	end
	return covered
end

-- Direct control: moves along a direction, sliding along blocked edges.
function movement.steer(m: Mover, terrain: Terrain, dx: number, dz: number, speed: number, dt: number): number
	local len = math.sqrt(dx * dx + dz * dz)
	if len < 1e-6 or speed <= 0 then
		m.moving = false
		return 0
	end
	local scale = math.min(1, len)
	dx, dz = dx / len, dz / len
	m.facingX, m.facingZ = dx, dz
	local total = speed * scale * dt
	local n = math.max(1, math.ceil(total / 0.4))
	local stepLen = total / n
	local sx, sz = m.x, m.z
	for _ = 1, n do
		local nx, nz = m.x + dx * stepLen, m.z + dz * stepLen
		if movement.lineClear(terrain, m.x, m.z, nx, nz) then
			m.x, m.z = nx, nz
		elseif dx ~= 0 and movement.walkable(terrain, nx, m.z) then
			m.x = nx
		elseif dz ~= 0 and movement.walkable(terrain, m.x, nz) then
			m.z = nz
		else
			break
		end
	end
	local covered = movement.distance(sx, sz, m.x, m.z)
	m.moving = covered > 1e-6
	return covered
end

return movement
