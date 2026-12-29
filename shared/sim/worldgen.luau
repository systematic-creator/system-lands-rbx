--!strict
-- Seeded cell generator (B023, spec 3.3). Macro geography is fixed; the seed varies node placement.

local rng = require("../core/rng")
local biomes = require("../data/biomes")
local nodes = require("../data/nodes")
local testCell = require("../data/cells/test_interior")
local world = require("./world")
local placement = require("./placement")
local movement = require("./movement")

local worldgen = {}

local function baseTile(x: number, z: number): string
	local road, stream, ford = biomes.road, biomes.stream, biomes.ford
	if x < biomes.seaWidth then
		return "WATER_BLOCKED"
	elseif z >= road.z0 and z <= road.z1 and x >= road.x0 then
		return "ROAD_OPEN"
	elseif x >= stream.x0 and x <= stream.x1 then
		return if z >= ford.z0 and z <= ford.z1 then "FORD_OPEN" else "WATER_BLOCKED"
	end
	return "OPEN_GROUND"
end

local function addObj(
	c: world.Cell,
	seed: number,
	id: string,
	def: string,
	x: number,
	z: number,
	authored: boolean
)
	local o: world.Obj = { id = id, def = def, x = x, z = z, authored = authored }
	if placement.isTree(def) then
		o.age, o.trait = placement.treeTraits(seed, c.cx, c.cz, id)
	end
	table.insert(c.objects, o)
	c.byId[id] = o
	if nodes[def].solid then
		world.setTile(c, x, z, "BLOCKED_OBSTACLE")
	end
end

-- layout(c, reserve, addObj) paints roads and authored sites in place of the test cell.
function worldgen.build(seed: number, cx: number, cz: number, layout: any?): world.Cell
	local biome = placement.cellBiome(cx, cz)
	local c = world.newCell(cx, cz, biome)
	local ox, oz = cx * 32, cz * 32
	for lz = 0, 31 do
		for lx = 0, 31 do
			c.tiles[world.index(lx, lz)] = baseTile(ox + lx, oz + lz)
		end
	end
	local used: { [number]: boolean } = {}
	local function reserve(lx: number, lz: number, r: number)
		for a = lx - r, lx + r do
			for b = lz - r, lz + r do
				if a >= 0 and b >= 0 and a < 32 and b < 32 then
					used[world.index(a, b)] = true
				end
			end
		end
	end

	if layout then
		layout(c, reserve, function(id: string, def: string, x: number, z: number)
			addObj(c, seed, id, def, x, z, true)
		end)
	elseif cx == testCell.cell[1] and cz == testCell.cell[2] then
		local h = testCell.hut
		for lx = h.x0, h.x1 do
			for lz = h.z0, h.z1 do
				local wall = lx == h.x0 or lx == h.x1 or lz == h.z0 or lz == h.z1
				local door = lz == h.z1 and lx >= h.door[1] and lx <= h.door[2]
				if wall and not door then
					world.setTile(c, ox + lx, oz + lz, "BLOCKED_OBSTACLE")
				end
				reserve(lx, lz, 2)
			end
		end
		table.insert(c.roofs, { x0 = ox + h.x0, z0 = oz + h.z0, x1 = ox + h.x1, z1 = oz + h.z1 })
		local l = testCell.lookout
		table.insert(c.lookouts, { id = l.id, x = ox + l.x, z = oz + l.z })
		world.setTile(c, ox + l.x, oz + l.z, "BLOCKED_OBSTACLE")
		reserve(l.x, l.z, 2)
		reserve(math.floor(testCell.start[1]), math.floor(testCell.start[2]), 3)
		for _, o in testCell.nodes do
			addObj(c, seed, o.id, o.def, ox + o.x, oz + o.z, true)
			reserve(o.x, o.z, 1)
		end
	end

	-- Keep a clear margin beside water and roads.
	for lz = 0, 31 do
		for lx = 0, 31 do
			if c.tiles[world.index(lx, lz)] ~= "OPEN_GROUND" then
				reserve(lx, lz, 1)
			end
		end
	end

	local counts = biomes.defs[biome].counts
	local ids = {}
	for id in counts do
		table.insert(ids, id)
	end
	table.sort(ids)
	local s = rng.newStream(seed, "cell:" .. c.key)
	local serial = 0
	for _, id in ids do
		if not placement.canSpawn(nodes[id], biome) then
			continue
		end
		local shore = id == "node.fishing_spot"
		for _ = 1, counts[id] do
			for _ = 1, 12 do
				local lx, lz = rng.nextInt(s, 1, 30), rng.nextInt(s, 1, 30)
				if shore then
					-- Fishing spots sit on the bank next to water.
					lx = if cx == 0 then biomes.seaWidth else biomes.stream.x0 - 32 * cx - 1
					if lx < 0 or lx > 31 then
						break
					end
				end
				local i = world.index(lx, lz)
				if c.tiles[i] == "OPEN_GROUND" and (shore or not used[i]) then
					serial += 1
					addObj(c, seed, "g" .. serial, id, ox + lx, oz + lz, false)
					reserve(lx, lz, 1)
					break
				end
			end
		end
	end
	return c
end

function worldgen.generate(seed: number, cx: number, cz: number): world.Cell
	return worldgen.build(seed, cx, cz, nil)
end

-- Number of separate walkable areas in a cell (orthogonal connectivity).
function worldgen.areas(c: world.Cell): number
	local seen: { [number]: boolean } = {}
	local count = 0
	for i = 1, 1024 do
		if not seen[i] and movement.isTraversable(c.tiles[i]) then
			count += 1
			seen[i] = true
			local stack = { i }
			while #stack > 0 do
				local j = table.remove(stack) :: number
				local lx, lz = (j - 1) % 32, (j - 1) // 32
				for _, d in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
					local a, b = lx + d[1], lz + d[2]
					if a >= 0 and b >= 0 and a < 32 and b < 32 then
						local k = world.index(a, b)
						if not seen[k] and movement.isTraversable(c.tiles[k]) then
							seen[k] = true
							table.insert(stack, k)
						end
					end
				end
			end
		end
	end
	return count
end

function worldgen.newWorld(seed: number): world.World
	return world.new(seed, biomes.width, biomes.height, worldgen.generate)
end

return worldgen
