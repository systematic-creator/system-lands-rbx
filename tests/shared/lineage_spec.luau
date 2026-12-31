--!strict
local t = require("./harness")
local serialize = require("../../shared/save/serialize")
local codec = require("../../shared/save/codec")
local aging = require("../../shared/sim/family/aging")
local lineage = require("../../shared/sim/family/lineage")

t.test("anchored clocks preserve partial player years through pause and reload", function()
	local p = serialize.blank(1)
	p.player.controlled_id = "a"
	p.lineages = { a = { age0 = 24, day0 = 3 }, b = { age0 = 17, day0 = 3 } }
	t.eq(aging.age(p, "b", 9), 17)
	t.eq(aging.age(p, "b", 10), 18)
	aging.setPlayerAging(p, 16, false)
	p = codec.decode(codec.encode(p))
	t.eq(aging.age(p, "a", 100), 24)
	aging.setPlayerAging(p, 100, true)
	t.eq(aging.age(p, "a", 101), 25)
	for n, label in { [0] = "Child", [17] = "Child", [18] = "Adult", [49] = "Adult", [50] = "Elder" } do
		t.eq(aging.stage(n), label)
	end
end)

t.test("aging disabled at creation freezes only the player", function()
	local p = serialize.blank(1)
	p.player.controlled_id = "a"
	p.header.settings.rules["rule.player_aging"] = false
	p.lineages = { a = { age0 = 24, day0 = 0 }, b = { age0 = 24, day0 = 0 } }
	t.eq(aging.age(p, "a", 28), 24)
	t.eq(aging.age(p, "b", 28), 28)
	aging.setPlayerAging(p, 28, true)
	t.eq(aging.age(p, "a", 42), 25)
end)

t.test("consent, age, exclusive ties and shared parents including adoption", function()
	local p = serialize.blank(2)
	p.lineages = {
		a = { age0 = 21, day0 = 0, p1 = "c" },
		b = { age0 = 20, day0 = 0 },
		c = { age0 = 50, day0 = 0 },
		d = { age0 = 25, day0 = 0, adopt = "c" },
	}
	for _, id in { "a", "b", "c", "d" } do
		t.ok(not lineage.partner(p, "a", id, 0, true, true))
	end
	t.ok(not lineage.partner(p, "a", "b", 7, true, false))
	t.ok(lineage.partner(p, "a", "b", 7, true, true))
	t.ok(not lineage.partner(p, "c", "b", 7, true, true))
	lineage.separate(p, "b")
	t.eq(p.unions.a, nil)
end)
t.finish("lineage_spec")
