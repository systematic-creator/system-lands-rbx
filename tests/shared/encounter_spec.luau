--!strict
local t = require("./harness")
local x = require("./arena")
local f = require("./fixture")
local actions = require("../../shared/sim/combat/actions")
local encounter = require("../../shared/sim/combat/encounter")
local enemy = require("../../shared/sim/ai/enemy")
local combat = require("../../shared/api/combat")
local play = require("../../shared/api/play")
local overworld = require("../../shared/api/overworld")
local party = require("../../shared/sim/party")
local inventory = require("../../shared/sim/inventory")
local serialize = require("../../shared/save/serialize")
local schema = require("../../shared/schema/save")
local codec = require("../../shared/save/codec")
local commands = require("../../shared/api/commands")

local function cmd(st: any, c: any): (boolean, any)
	local ok, why = commands.validate(c)
	assert(ok, why)
	return st.commands[c.type](c, {})
end
local function run(st: any, secs: number): { any }
	local out = {}
	for _ = 1, math.floor(secs * 10 + 0.5) do
		play.step(st, 0.1, out)
	end
	return out
end
local function world3(): (any, any, any)
	local st = play.new(f.road)
	party.add(st.party, "m1", "A", 16, 16)
	party.add(st.party, "m2", "B", 15, 17)
	party.add(st.party, "m3", "C", 15, 15)
	party.control(st.party, "m1")
	local w = serialize.attach(st, f.W1, 42)
	return st, w, combat.install(st, 16, 16)
end
t.test("budgets", function()
	t.eq(encounter.budget(1), 2)
	t.eq(encounter.budget(2), 3)
	t.eq(encounter.budget(3), 4)
	t.eq(encounter.budget(3, true), 4.5)
	t.eq(#encounter.choose(combat.TEST_FIGHTS.hounds, 2), 2)
end)
t.test("strike mode is fixed at start; dodge avoids", function()
	local a = x.new()
	local p = x.ally(a, "p", 0, 0)
	local e = x.foe(a, "e", "tpl.npc.barkcutter", 1, 0)
	actions.strike(a, p, e, false, true)
	actions.step(a, p, 0.2)
	t.eq(a.out[1].type, "Hit")
	actions.strike(a, e, p, false, false)
	actions.dodge(a, p, 0, 0.0001)
	p.mover.x, p.mover.z = 0, 0
	e.act.left = 0.1
	actions.step(a, e, 0.1)
	t.eq(a.out[2].type, "Miss")
end)
t.test("people surrender; downed winners wake at 10%", function()
	local a = x.new()
	local p = x.ally(a, "p", 0, 0)
	local q = x.ally(a, "q", 0, 1)
	local e = x.foe(a, "e", "tpl.npc.barkcutter", 1, 0)
	enemy.onAttacked(e, p)
	t.eq(encounter.update(a), "start")
	actions.hurt(a, q, 999)
	actions.hurt(a, e, 60)
	t.eq(e.state, "surrendered")
	t.eq(encounter.update(a), "end")
	t.eq(q.hp, 10)
	t.ok(q.wounded)
end)
t.test("3-on-4 fights are winnable", function()
	for _, kind in { "hounds", "cutters" } do
		local st, _, a = world3()
		cmd(st, { type = "SetControl" })
		t.ok((cmd(st, { type = "TestFight", kind = kind })))
		cmd(st, { type = "IssueOrder", member = "all", kind = "Attack" })
		local result
		for _ = 1, 1200 do
			for _, e in run(st, 0.1) do
				if e.type == "CombatEnd" then
					result = e
				end
			end
			if result then
				break
			end
			for _, m in st.party.members do
				if #m.queue.items == 0 and a.active then
					cmd(st, { type = "IssueOrder", member = m.id, kind = "Attack" })
				end
			end
		end
		t.ok(result and not result.wipe, kind)
	end
end)
t.test("direct attack and ordered attack", function()
	local st, _, a = world3()
	local e = combat.addFoe(st, "e1", "tpl.npc.barkcutter", 17, 16)
	cmd(st, { type = "Attack" })
	t.ok(a.byId.m1.act.direct)
	cmd(st, { type = "IssueOrder", member = "m2", kind = "Attack", target = e.id })
	for _ = 1, 20 do
		run(st, 0.1)
		if a.byId.m2.act then
			break
		end
	end
	t.eq(a.byId.m2.act.direct, false)
	-- D64: combat drops time to 1x on start but does not lock it.
	t.ok((cmd(st, { type = "SetSpeed", speed = 2 })))
	t.eq(st.clock.speed, 2)
end)

t.test("combat start drops to 1x and speed can be raised during the fight (D64)", function()
	local st, _, a = world3()
	t.ok((cmd(st, { type = "SetSpeed", speed = 5 })))
	t.ok((cmd(st, { type = "TestFight", kind = "hounds" })))
	cmd(st, { type = "IssueOrder", member = "all", kind = "Attack" })
	for _ = 1, 1200 do
		run(st, 0.1)
		if a.active then
			break
		end
	end
	t.ok(a.active)
	t.eq(st.clock.speed, 1)
	t.ok((cmd(st, { type = "SetSpeed", speed = 2 })))
	t.eq(st.clock.speed, 2)
	t.ok((cmd(st, { type = "SetSpeed", speed = 5 })))
	t.eq(st.clock.speed, 5)
	run(st, 0.5)
	t.eq(st.clock.speed, 5)
end)
t.test("wipe drops a recoverable pack", function()
	local st, w, a = world3()
	inventory.add(w.inventories.m1, { def = "item.wood", qty = 3 })
	inventory.add(w.inventories.m1, { def = "item.berries", qty = 2 })
	for _, m in st.party.members do
		m.mover.x += 20
	end
	cmd(st, { type = "TestFight", kind = "wipe" })
	run(st, 0.1)
	t.eq(a.byId.m1.hp, 30)
	t.eq(a.byId.m1.fatigue, 20)
	t.eq(a.byId.m1.mover.x, 16)
	t.eq(inventory.count(w.inventories.m1, "item.wood"), 0)
	t.eq(inventory.count(w.inventories.m1, "item.berries"), 2)
	a.byId.m1.mover.x = 36
	t.ok((cmd(st, { type = "Interact" })))
	t.eq(inventory.count(w.inventories.m1, "item.wood"), 3)
	t.ok(next(a.packs) == nil)
end)
t.test("combat survives save and load", function()
	local st, _, a = world3()
	local e = combat.addFoe(st, "e1", "tpl.npc.barkcutter", 18, 16)
	enemy.onAttacked(e, a.byId.m1)
	cmd(st, { type = "SetStance", member = "m2", stance = "Guard" })
	run(st, 0.2)
	a.byId.m1.hp = 77
	local p = codec.decode(codec.encode(serialize.write(st)))
	local ok, why = schema.validate(p, f.index)
	t.ok(ok, why)
	local st2 = play.new(f.road)
	serialize.read(st2, f.W1, p)
	local b = combat.install(st2, 16, 16)
	t.ok(b.active)
	t.eq(b.byId.m1.hp, 77)
	t.eq(b.byId.m2.stance, "Guard")
	t.eq(b.byId.e1.meter.state, "Alerted")
	t.ok(b.byId.e1.cooldown >= 2)
end)
t.test("test fights and crowd work in the generated world", function()
	local st = overworld.new(play, 42)
	overworld.populate(st)
	serialize.attach(st, f.W1, 42)
	overworld.install(st)
	combat.install(st, overworld.start())
	t.ok((cmd(st, { type = "TestFight", kind = "mossbell" })))
	t.ok((cmd(st, { type = "TestFight", kind = "crowd" })))
	run(st, 1)
	local s = play.snapshot(st).combat
	t.eq(s.full, 24)
	t.ok(s.reduced > 10)
	t.ok((schema.validate(serialize.write(st), f.index)))
end)
t.finish("encounter_spec")
