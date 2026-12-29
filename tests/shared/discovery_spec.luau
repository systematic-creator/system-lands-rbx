--!strict
local t = require("./harness")
local f = require("./fixture")
local discovery = require("../../shared/sim/discovery")
local deltas = require("../../shared/sim/deltas")
local overworld = require("../../shared/api/overworld")
local play = require("../../shared/api/play")
local world = require("../../shared/sim/world")
local serialize = require("../../shared/save/serialize")
local schema = require("../../shared/schema/save")
local codec = require("../../shared/save/codec")

t.test("discovery only rises", function()
	local m = {}
	t.ok(discovery.enter(m, 70, 200))
	t.ok(not discovery.raise(m, 2, 6, discovery.RUMORED))
	t.eq(discovery.lookout(m, 2, 6, 20, 12), 24)
	t.eq(discovery.get(m, 2, 6), discovery.EXPLORED)
end)

t.test("regrowth rules", function()
	local d = {}
	local tree = { id = "a", def = "node.tree", age = "age.young", trait = "trait.mana_dense" }
	local n, trait = deltas.harvest(d, "k", tree, 2, 0)
	t.eq(n, 2)
	t.ok(trait)
	local _, again = deltas.harvest(d, "k", tree, 4, 10)
	t.ok(not again)
	t.eq(deltas.charges(d, "k", tree, 6 * 1200), 0)
	t.eq(deltas.charges(d, "k", tree, 8 * 1200), 6)
	local _, third = deltas.harvest(d, "k", tree, 1, 8 * 1200)
	t.ok(third)
	local bush = { id = "b", def = "node.berry_bush" }
	deltas.harvest(d, "k", bush, 8, 0)
	t.eq(deltas.charges(d, "k", bush, 1200), 2)
	local rock = { id = "c", def = "node.stone_deposit" }
	deltas.harvest(d, "k", rock, 6, 0)
	t.eq(deltas.charges(d, "k", rock, 1e6), 0)
	deltas.remove(d, "k", "c")
	t.ok(deltas.isRemoved(d, "k", "c"))
end)

t.test("harvest, discovery and tree age survive reload", function()
	local st = overworld.new(play, 99)
	overworld.populate(st)
	serialize.attach(st, f.W1, 99)
	overworld.install(st)
	local m = st.party.members[1]
	m.mover.x, m.mover.z = 64 + 11.5, 192 + 10.5
	local out = {}
	t.ok(st.commands.Interact({}, out))
	t.ok(string.find(out[1].text, "Young oak"))
	local before = (world.cell(st.extra.overworld.world, 14, 3) :: any).objects[1]
	local p = codec.decode(codec.encode(serialize.write(st)))
	local ok, why = schema.validate(p, f.index)
	t.ok(ok, why)
	local st2 = overworld.new(play, p.header.seed)
	serialize.read(st2, f.W1, p)
	overworld.install(st2)
	local ow = st2.extra.overworld
	local cell = world.cell(ow.world, 2, 6) :: any
	t.ok(overworld.isDepleted(st2, "2_6", cell.byId.t_oak))
	t.eq(discovery.get(ow.map, 2, 6), discovery.EXPLORED)
	t.eq((world.cell(ow.world, 14, 3) :: any).objects[1].age, before.age)
end)

t.test("the interior can be entered by pathing", function()
	local st = overworld.new(play, 5)
	overworld.populate(st)
	serialize.attach(st, f.W1, 5)
	overworld.install(st)
	local x, z = overworld.start()
	t.ok(st.party.pather(x, z, 64 + 22.5, 192 + 8.5))
	local ok = st.commands.IssueOrder({ member = "m2", kind = "Move", x = 600.5, z = 208.5 }, {})
	t.ok(not ok)
end)

t.finish("discovery_spec")
