--!strict
-- Cell model (B023, spec 3.3). Cells are 32 x 32 tiles and are generated on demand.

local movement = require("./movement")

export type Obj = {
	id: string,
	def: string,
	x: number, -- global tile
	z: number,
	age: string?,
	trait: string?,
	authored: boolean,
}

export type Cell = {
	cx: number,
	cz: number,
	key: string,
	biome: string,
	tiles: { string }, -- 1-based, row-major
	objects: { Obj },
	byId: { [string]: Obj },
	roofs: { { x0: number, z0: number, x1: number, z1: number } },
	lookouts: { { id: string, x: number, z: number } },
	-- Authored layout only (B070).
	props: { any }?,
	cover: { [number]: boolean }?,
	brush: { any }?,
	low: { [number]: boolean }?,
	under: { [number]: string }?, -- ground drawn beneath props
}

export type World = {
	seed: number,
	width: number,
	height: number,
	cells: { [string]: Cell },
	generate: (seed: number, cx: number, cz: number) -> Cell,
}

local world = {}
world.SIZE = 32

local keyCache: { [number]: string } = {}

function world.key(cx: number, cz: number): string
	if cx >= 0 and cz >= 0 and cx < 1024 and cz < 1024 and cx % 1 == 0 and cz % 1 == 0 then
		local i = cz * 1024 + cx
		local k = keyCache[i]
		if not k then
			k = cx .. "_" .. cz
			keyCache[i] = k
		end
		return k
	end
	return cx .. "_" .. cz
end

function world.parseKey(key: string): (number, number)
	local a, b = string.match(key, "^(%-?%d+)_(%-?%d+)$")
	return tonumber(a) or 0, tonumber(b) or 0
end

function world.cellOf(x: number, z: number): (number, number)
	return math.floor(x / 32), math.floor(z / 32)
end

function world.cellDistance(ax: number, az: number, bx: number, bz: number): number
	return math.max(math.abs(ax - bx), math.abs(az - bz))
end

function world.index(lx: number, lz: number): number
	return lz * 32 + lx + 1
end

function world.newCell(cx: number, cz: number, biome: string): Cell
	return {
		cx = cx,
		cz = cz,
		key = world.key(cx, cz),
		biome = biome,
		tiles = table.create(1024, "OPEN_GROUND"),
		objects = {},
		byId = {},
		roofs = {},
		lookouts = {},
	}
end

function world.new(
	seed: number,
	width: number,
	height: number,
	generate: (number, number, number) -> Cell
): World
	return { seed = seed, width = width, height = height, cells = {}, generate = generate }
end

function world.inBounds(w: World, cx: number, cz: number): boolean
	return cx >= 0 and cz >= 0 and cx < w.width and cz < w.height
end

function world.cell(w: World, cx: number, cz: number): Cell?
	if not world.inBounds(w, cx, cz) then
		return nil
	end
	local k = world.key(cx, cz)
	local c = w.cells[k]
	if not c then
		c = w.generate(w.seed, cx, cz)
		w.cells[k] = c
	end
	return c
end

function world.release(w: World, key: string)
	w.cells[key] = nil
end

function world.tile(w: World, tx: number, tz: number): string
	local cx, cz = tx // 32, tz // 32
	local c = world.cell(w, cx, cz)
	if not c then
		return "BLOCKED_OBSTACLE"
	end
	return c.tiles[(tz - cz * 32) * 32 + (tx - cx * 32) + 1]
end

function world.terrain(w: World): movement.Terrain
	return function(tx, tz)
		return world.tile(w, tx, tz)
	end
end

function world.cellTile(c: Cell, tx: number, tz: number): string
	return c.tiles[world.index(tx - c.cx * 32, tz - c.cz * 32)]
end

function world.setTile(c: Cell, tx: number, tz: number, kind: string)
	c.tiles[world.index(tx - c.cx * 32, tz - c.cz * 32)] = kind
end

-- Nearest walkable tile center beside (tx, tz), preferring the one closest to (fromX, fromZ).
function world.beside(
	terrain: movement.Terrain,
	tx: number,
	tz: number,
	fromX: number,
	fromZ: number
): (number?, number?)
	local bx, bz, best = nil, nil, math.huge
	for dx = -1, 1 do
		for dz = -1, 1 do
			if (dx ~= 0 or dz ~= 0) and movement.isTraversable(terrain(tx + dx, tz + dz)) then
				local d = movement.distance(fromX, fromZ, tx + dx + 0.5, tz + dz + 0.5)
				if d < best then
					bx, bz, best = tx + dx + 0.5, tz + dz + 0.5, d
				end
			end
		end
	end
	return bx, bz
end

return world
