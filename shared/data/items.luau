--!strict
-- Item definitions (spec 4.5, tags from R45 section 8). S2 needs this subset; B061 adds the rest.

export type Item = {
	id: string,
	name: string,
	weight: number,
	value: number,
	stack: number,
	durable: boolean,
	tags: { string },
	damage: string?,
}

local items: { [string]: Item } = {}

local function add(
	key: string,
	name: string,
	weight: number,
	value: number,
	stack: number,
	tags: { string },
	damage: string?
)
	local id = "item." .. key
	items[id] = {
		id = id,
		name = name,
		weight = weight,
		value = value,
		stack = stack,
		durable = stack == 1,
		tags = tags,
		damage = damage,
	}
end

add("berries", "Berries", 0.05, 2, 20, { "use.food", "mat.produce" })
add("fiber", "Fiber", 0.1, 3, 20, { "use.raw", "mat.fiber" })
add("wood", "Wood", 1, 4, 20, { "use.raw", "mat.wood" })
add("stone", "Stone", 1.5, 4, 20, { "use.raw", "mat.stone" })
add("field_herb", "Field herb", 0.05, 4, 20, { "use.raw", "mat.herb" })
add("raw_fish", "Raw fish", 0.4, 6, 20, { "use.food", "mat.catch" })
add("bandage", "Bandage", 0.2, 7, 20, { "use.medicine" })
add("arrow", "Arrow", 0.05, 2, 50, { "use.ammo", "mat.wood" })
add("fiber_wrap", "Fiber wrap", 0.4, 14, 1, { "use.armor", "mat.fiber" })
add("simple_bow", "Simple bow", 1.2, 20, 1, { "use.weapon", "mat.wood" }, "dmg.pierce")

add(
	"stone_knife",
	"Stone knife",
	0.5,
	20,
	1,
	{ "use.weapon", "use.tool", "use.cutter", "mat.stone" },
	"dmg.cut"
)
add("stone_axe", "Stone axe", 2, 24, 1, { "use.weapon", "use.tool", "use.chopper", "mat.stone" }, "dmg.cut")
add("wooden_shield", "Wooden shield", 2.5, 23, 1, { "use.shield", "mat.wood" })

return items
