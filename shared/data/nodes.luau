--!strict
-- Gathering nodes (spec 4.5). Used by S3 placement; B061 and B062 extend this for gathering.

export type Node = {
	id: string,
	name: string,
	item: string,
	charges: number,
	regrow: string, -- "plant" | "tree" | "none"
	solid: boolean,
	tags: { string },
	spawn_biomes: { string },
}

local nodes: { [string]: Node } = {}
local function add(
	key: string,
	name: string,
	item: string,
	charges: number,
	regrow: string,
	tags: { string },
	biomes: { string }
)
	local id = "node." .. key
	nodes[id] = {
		id = id,
		name = name,
		item = "item." .. item,
		charges = charges,
		regrow = regrow,
		solid = table.find(tags, "feat.tree") ~= nil or key == "stone_deposit",
		tags = tags,
		spawn_biomes = biomes,
	}
end

add(
	"berry_bush",
	"Berry bush",
	"berries",
	8,
	"plant",
	{ "origin.nature", "feat.plant", "mat.produce" },
	{ "biome.meadow", "biome.forest" }
)
add(
	"fiber_plant",
	"Fiber plant",
	"fiber",
	8,
	"plant",
	{ "origin.nature", "feat.plant", "mat.fiber" },
	{ "biome.riverbank", "biome.meadow" }
)
add(
	"field_herb",
	"Field herb",
	"field_herb",
	4,
	"plant",
	{ "origin.nature", "feat.plant", "mat.herb", "rarity.uncommon" },
	{ "biome.riverbank", "biome.meadow" }
)
add(
	"tree",
	"Oak",
	"wood",
	6,
	"tree",
	{ "origin.nature", "feat.tree", "mat.wood" },
	{ "biome.forest", "biome.ancient_forest" }
)
add(
	"tree_alder",
	"Alder",
	"wood",
	6,
	"tree",
	{ "origin.nature", "feat.tree", "mat.wood" },
	{ "biome.riverbank", "biome.coast" }
)
add("fallen_tree", "Fallen tree", "wood", 4, "none", { "origin.nature", "feat.blockade", "mat.wood" }, {})
add(
	"stone_deposit",
	"Stone deposit",
	"stone",
	6,
	"none",
	{ "origin.nature", "feat.rock", "mat.stone" },
	{ "biome.gully", "biome.forest" }
)
add(
	"shore_stones",
	"Shore stones",
	"stone",
	3,
	"plant",
	{ "origin.nature", "feat.rock", "mat.stone" },
	{ "biome.coast" }
)
add(
	"fishing_spot",
	"Fishing spot",
	"raw_fish",
	6,
	"plant",
	{ "origin.nature", "feat.shoal", "mat.catch" },
	{ "biome.riverbank", "biome.coast" }
)

return nodes
