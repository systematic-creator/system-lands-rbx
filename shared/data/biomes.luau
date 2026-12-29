--!strict
-- Biome generation settings and the fixed macro geography of Valewood (B024, spec 4.2).
-- B070 replaces this coarse layout with the detailed one.

local biomes: any = {}

-- counts: how many of each node generation tries to place in one cell.
biomes.defs = {
	["biome.forest"] = {
		name = "Forest",
		ground = { 78, 112, 62 },
		counts = { ["node.tree"] = 22, ["node.berry_bush"] = 2, ["node.stone_deposit"] = 1 },
	},
	["biome.ancient_forest"] = {
		name = "Ancient forest",
		ground = { 58, 88, 60 },
		counts = { ["node.tree"] = 26 },
		ancient = true,
		danger = "danger.moderate",
	},
	["biome.meadow"] = {
		name = "Meadow",
		ground = { 118, 150, 78 },
		counts = { ["node.berry_bush"] = 4, ["node.fiber_plant"] = 4, ["node.field_herb"] = 1 },
	},
	["biome.coast"] = {
		name = "Coast",
		ground = { 196, 182, 140 },
		counts = { ["node.tree_alder"] = 4, ["node.shore_stones"] = 4, ["node.fishing_spot"] = 1 },
	},
	["biome.riverbank"] = {
		name = "Riverbank",
		ground = { 96, 128, 84 },
		counts = {
			["node.tree_alder"] = 10,
			["node.fiber_plant"] = 4,
			["node.field_herb"] = 1,
			["node.fishing_spot"] = 1,
		},
	},
	["biome.gully"] = { name = "Gully", ground = { 140, 112, 92 }, counts = { ["node.stone_deposit"] = 6 } },
	["biome.farmland"] = { name = "Farmland", ground = { 150, 136, 84 }, counts = {} },
}

biomes.width = 20
biomes.height = 12
biomes.default = "biome.forest"
biomes.grove = { 14, 3 }

local cells: { [string]: string } = {}
local function set(x: number, z: number, b: string)
	cells[x .. "_" .. z] = "biome." .. b
end
for z = 0, 11 do
	set(0, z, "coast")
	set(9, z, "riverbank")
end
set(1, 4, "coast")
set(10, 7, "riverbank")
for _, c in { { 2, 6 }, { 7, 5 }, { 6, 5 }, { 8, 6 }, { 16, 6 } } do
	set(c[1], c[2], "meadow")
end
set(13, 7, "farmland")
set(12, 8, "gully")
for x = 8, 11 do
	if x ~= 9 then
		set(x, 1, "gully")
	end
end
for x = 12, 13 do
	for z = 10, 11 do
		set(x, z, "ancient_forest")
	end
end
biomes.cells = cells

-- Main track near row 6, in global tiles.
biomes.road = { z0 = 6 * 32 + 15, z1 = 6 * 32 + 17, x0 = 2 * 32 + 16 }
-- Sea along the west edge.
biomes.seaWidth = 12
-- A stream running north-south through column 9, bridged by the road, with a 24-tile ford (6 x 4) in cell (9, 8).
biomes.stream = { x0 = 9 * 32 + 13, x1 = 9 * 32 + 18 }
biomes.ford = { z0 = 8 * 32 + 14, z1 = 8 * 32 + 17 }

-- Opening route cells: every tree there is young and none is mana-dense.
local opening: { [string]: boolean } = {}
for x = 2, 16 do
	opening[x .. "_6"] = true
end
opening["6_5"], opening["7_5"] = true, true
biomes.opening = opening

return biomes
