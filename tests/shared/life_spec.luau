--!strict
local t = require("./harness")
local serialize = require("../../shared/save/serialize")
local codec = require("../../shared/save/codec")
local f = require("./fixture")
local schema = require("../../shared/schema/save")
local life = require("../../shared/sim/family/life")
local inherit = require("../../shared/sim/family/inherit")
local aging = require("../../shared/sim/family/aging")

local function family(seed: number): any
	local p = serialize.blank(seed)
	p.lineages = { a = { age0 = 21, day0 = 0 }, b = { age0 = 42, day0 = 0 } }
	p.unions = { a = "b", b = "a" }
	p.households.h = { members = { "a", "b" }, food = 1, home = "loc.vw.asterisk" }
	return p
end

local function winningSeed(): number
	for i = 1, 1000 do
		if life.birth(family(i), "h", 14, 79, 80) then
			return i
		end
	end
	error("no birth")
end

t.test("fortnight, food, age, capacity, consent and replay", function()
	local seed = winningSeed()
	local p = family(seed)
	t.eq(life.birth(p, "h", 13, 79, 80), nil)
	t.eq(life.birth(p, "h", 14, 80, 80), nil)
	t.eq(life.birth(p, "h", 14, 79, 80), nil)
	p = family(seed)
	p.households.h.food = 0
	t.eq(life.birth(p, "h", 14, 79, 80), nil)
	p = family(seed)
	p.lineages.b.age0 = 43
	t.eq(life.birth(p, "h", 14, 79, 80), nil)
	p = family(seed)
	p.households.h.members = { "a", "b", "c", "d", "e", "f" }
	t.eq(life.birth(p, "h", 14, 79, 80), nil)
	p = family(seed)
	p.player.controlled_id = "a"
	t.eq(life.birth(p, "h", 14, 79, 80).kind, "offer")
	p = codec.decode(codec.encode(p))
	t.eq(life.birth(codec.copy(p), "h", 14, 79, 80, true, false), nil)
	local born = life.birth(p, "h", 14, 79, 80, true, true)
	p = codec.decode(codec.encode(p))
	t.eq(p.lineages[born.person].p2, "b")
	t.eq(life.birth(p, "h", 14, 79, 80, true, true), nil)
	t.eq(#p.households.h.members, 3)
end)

t.test("lone adult adoption cooldown survives reload", function()
	local p = family(1)
	p.unions = {}
	p.households.h.members = { "a" }
	for _, id in { "c", "d" } do
		p.lineages[id] = { age0 = 3, day0 = 0, council = true }
	end
	t.ok(life.adopt(p, "h", "a", "c", 0))
	p = codec.decode(codec.encode(p))
	t.ok(not life.adopt(p, "h", "a", "d", 27))
	t.ok(life.adopt(p, "h", "a", "d", 28))
end)

t.test("authored passing waits for replacement and settles once through serializer", function()
	local st, w = f.world()
	local p = w.base
	local data = family(w.seed)
	p.lineages, p.households, p.unions = data.lineages, data.households, data.unions
	local age = aging.passingAge(w.seed, "a")
	t.ok(age >= 60 and age <= 72)
	p.lineages.a = { age0 = age - 1, day0 = 0, authoredRole = true }
	p.property.a = { tallies = 10, goods = { "item.bandage" } }
	p.debts.a = 3
	t.eq(life.passing(p, "h", "a", 7), nil)
	p.lineages.a.understudy = "b"
	t.eq(life.passing(p, "h", "a", 6), nil)
	t.eq(life.passing(p, "h", "a", 7).kind, "notice")
	local saved = codec.decode(codec.encode(serialize.write(st)))
	local valid, why = schema.validate(saved, f.index)
	t.ok(valid, why)
	t.eq(life.passing(saved, "h", "a", 7), nil)
	t.ok(not inherit.apply(saved, "a", saved.households.h))
	t.eq(saved.property.a.claims[1].owner, "b")
	t.eq(saved.property.a.storage.goods[1], "item.bandage")
	t.eq(saved.property.a.tallies, 7)
end)

t.test("equal child claims, guardian, parents, siblings, dependents and settlement", function()
	local p = family(1)
	p.unions = {}
	p.lineages.a.died = 0
	p.lineages.a.p1 = "parent"
	p.lineages.parent = { age0 = 55, day0 = 0 }
	p.lineages.sibling = { age0 = 22, day0 = 0, p2 = "parent" }
	p.lineages.b.dependent = true
	p.lineages.c = { age0 = 4, day0 = 0, p1 = "a", guardian = "b" }
	p.lineages.d = { age0 = 3, day0 = 0, adopt = "a" }
	for _, key in { "c", "parent", "sibling", "b", "loc.vw.asterisk" } do
		local q = codec.copy(p)
		inherit.apply(q, "a", q.households.h)
		local claims = q.property.a.claims
		t.eq(claims[1].owner, key)
		if key == "c" then
			t.eq(#claims, 2)
			t.eq(claims[1].holder, "b")
			t.eq(claims[2].owner, "d")
			p.lineages.d = nil
		end
		p.lineages[key] = nil
	end
end)
t.finish("life_spec")
