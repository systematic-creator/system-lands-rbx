--!strict
local t = require("./harness")
local f = require("./fixture")
local tagstore = require("../../shared/core/tagstore")
local tagalias = require("../../shared/save/tagalias")
local migrate = require("../../shared/save/migrate")
local inv = require("../../shared/sim/inventory")
local serialize = require("../../shared/save/serialize")
local codec = require("../../shared/save/codec")
local play = require("../../shared/api/play")

local M = "trait.mana_dense"

t.test("only instance tags are storable, at most two", function()
	local list = tagstore.add(f.index, nil, M)
	t.listEq(list :: any, { M })
	local _, err = tagstore.add(f.index, nil, "mat.wood")
	t.ok(err)
	t.eq(tagstore.remove(list, M), nil)
	t.eq((tagstore.normalize({ "a.a", "a.b", "a.c" })), nil)
	t.ok(not tagstore.validate(f.index, {}))
end)

t.test("tagged wood stacks apart and survives a save", function()
	local st, w = f.world()
	local i = w.inventories.m1
	inv.add(i, { def = "item.wood", qty = 3 })
	inv.add(i, { def = "item.wood", qty = 1, tg = { M } })
	inv.add(i, { def = "item.wood", qty = 1 })
	t.eq(inv.count(i, "item.wood"), 5)
	t.eq(inv.count(i, "item.wood", true), 4)
	local p = codec.decode(codec.encode(serialize.write(st)))
	local st2 = play.new(f.road)
	local w2 = serialize.read(st2, f.W1, p)
	t.eq(inv.countTagged(w2.inventories, M), 1)
	local last = w2.inventories.m1.items[#w2.inventories.m1.items]
	t.eq(inv.unitValue(last), 6)
end)

t.test("aliases resolve before validation; unknown tags fail", function()
	local index = table.clone(f.index)
	index.aliases = { ["trait.old_name"] = M }
	local p = f.payload()
	table.insert(p.inventories.m1.items, { def = "item.wood", qty = 1, tg = { "trait.old_name" } })
	local out, changed = migrate.prepare(p, 1, index)
	t.ok(out and changed)
	t.eq(p.inventories.m1.items[4].tg[1], "trait.old_name")
	t.eq(tagalias.apply(p, f.index), 0)
	t.eq((migrate.prepare(p, 1, f.index)), nil)
end)

t.test("effective tag cache", function()
	local c = tagstore.newCache()
	local n = 0
	local function build()
		n += 1
		return { typeTags = { "mat.wood" } }
	end
	tagstore.effective(c, "k", build)
	tagstore.effective(c, "k", build)
	tagstore.invalidate(c, "k")
	tagstore.effective(c, "k", build)
	t.eq(n, 2)
end)

t.finish("tagstore_spec")
