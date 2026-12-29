--!strict
-- Tests for tag sets, effective tags, inheritance, queries and the registry (B004, B005).
-- Run: lune run tests/shared/tags_spec

local t = require("./harness")
local tags = require("../../shared/core/tags")
local tagquery = require("../../shared/core/tagquery")
local schema = require("../../shared/schema/tags")
local registry = require("../../shared/data/tags")

local index = tags.buildIndex(registry)

t.test("registry validates and has the spec counts", function()
	local report = schema.validateRegistry(registry)
	t.ok(report.ok, table.concat(report.errors, "; "))
	t.eq(report.total, 188)
	t.eq(report.active, 149)
	t.eq(report.reserved, 39)
	t.eq(report.families, 22)
end)

t.test("registry validator rejects broken rows", function()
	local broken = {
		schemaVersion = 1,
		families = registry.families,
		tags = {
			{
				id = "mat.Bad",
				family = "mat",
				label_key = "x",
				description_key = "x",
				definition = "x",
				source = { "type" },
				visibility = "discoverable",
				consumers = {},
				availability = "active",
				transferable = false,
				since = "first-loop",
			},
		},
		aliases = { wood = "mat.timber" },
	}
	local report = schema.validateRegistry(broken)
	t.ok(not report.ok)
	t.ok(#report.errors >= 3, "several errors: " .. table.concat(report.errors, "; "))
end)

t.test("tag ID format rules", function()
	t.ok(tags.isValidId("trait.mana_dense"))
	t.ok(not tags.isValidId("trait."))
	t.ok(not tags.isValidId("Trait.wood"))
	t.ok(not tags.isValidId("mat.wood.extra"))
	t.ok(not tags.isValidId("mat.wood_"))
	t.ok(not tags.isValidId("mat.1wood"))
end)

t.test("aliases resolve to registry IDs", function()
	t.eq(tags.canonical(index, "craft"), "role.production")
	t.eq(tags.canonical(index, "mat.wood"), "mat.wood")
	t.eq(tags.canonical(index, "nothing.here"), nil)
end)

t.test("effective tags follow the resolution order and defaults", function()
	local set = tags.resolve({
		typeTags = { "feat.tree" },
		inheritedFrom = { "origin.nature" },
		instance = { "age.old", "trait.mana_dense" },
		derivedInstance = { "biome.forest" },
		defaults = { rarity = "rarity.common" },
	})
	t.listEq(
		tags.toSortedList(set),
		{ "age.old", "biome.forest", "feat.tree", "origin.nature", "rarity.common", "trait.mana_dense" }
	)
	local rare = tags.resolve({ typeTags = { "rarity.rare" }, defaults = { rarity = "rarity.common" } })
	t.ok(not rare["rarity.common"], "default not applied when family present")
end)

t.test("inheritance passes only the source's own type tags", function()
	local passed = tags.inheritable({ "use.raw", "mat.wood" }, { "dmg.cut" })
	t.listEq(passed, { "dmg.cut", "mat.wood", "use.raw" })
end)

t.test("queries match all, any and none", function()
	local wood = tags.fromList({ "mat.wood", "use.raw" })
	local dense = tags.fromList({ "mat.wood", "use.raw", "trait.mana_dense" })
	local q = tagquery.compile(index, { all = { "mat.wood", "use.raw" }, none = { "trait.mana_dense" } })
	t.ok(q.ok, table.concat(q.errors, "; "))
	t.ok(tagquery.matches(q, wood))
	t.ok(not tagquery.matches(q, dense))
	local any = tagquery.compile(index, { any = { "mat.herb", "mat.wood" } })
	t.ok(tagquery.matches(any, wood))
end)

t.test("oneOf matches when any alternative matches", function()
	local q = tagquery.compile(index, { oneOf = { { all = { "mat.herb" } }, { all = { "mat.wood" } } } })
	t.ok(q.ok, table.concat(q.errors, "; "))
	t.ok(tagquery.matches(q, tags.fromList({ "mat.wood" })))
	t.ok(not tagquery.matches(q, tags.fromList({ "mat.stone" })))
	local nested = tagquery.compile(index, { oneOf = { { oneOf = { { all = { "mat.wood" } } } } } })
	t.ok(not nested.ok, "nested oneOf rejected")
end)

t.test("invalid queries match nothing", function()
	local wood = tags.fromList({ "mat.wood" })
	for _, bad in
		{
			{},
			{ all = { "mat.unobtainium" } },
			{ all = { "elem.ice" } },
			{ all = { "mat.wood" }, none = { "mat.wood" } },
			{ bogus = { "mat.wood" } },
		}
	do
		local q = tagquery.compile(index, bad)
		t.ok(not q.ok, "should be invalid")
		t.ok(not tagquery.matches(q, wood), "invalid never matches")
		local results, errors = tagquery.select(q, { { definitionId = "item.wood", tags = wood } })
		t.eq(#results, 0)
		t.ok(#errors > 0)
	end
end)

t.test("select returns each entity once in stable ID order", function()
	local q = tagquery.compile(index, { all = { "mat.wood" } })
	local wood = tags.fromList({ "mat.wood", "use.raw" })
	local results = tagquery.select(q, {
		{ definitionId = "item.wood", instanceId = "b", tags = wood },
		{ definitionId = "item.branch", tags = wood },
		{ definitionId = "item.wood", instanceId = "a", tags = wood },
		{ definitionId = "item.wood", instanceId = "a", tags = wood },
		{ definitionId = "item.stone", tags = tags.fromList({ "mat.stone" }) },
	})
	local keys = {}
	for _, r in results do
		table.insert(keys, r.definitionId .. "/" .. (r.instanceId or ""))
	end
	t.listEq(keys, { "item.branch/", "item.wood/a", "item.wood/b" })
end)

t.finish("tags_spec")
