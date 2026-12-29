--!strict
local t = require("./harness")
local x = require("./arena")
local k = require("./sneaky")
local s = require("./story")
local actions = require("../../shared/sim/combat/actions")
local enemy = require("../../shared/sim/ai/enemy")
local auto = require("../../shared/sim/ai/autonomy")
local autonomy = require("../../shared/api/autonomy")
local contracts = require("../../shared/api/contracts")
local inventory = require("../../shared/sim/inventory")
local d = require("../../shared/data/autonomy")

local HOUND = "creature.greyroot_hound"
local function setup(dist: number): (any, any, any, any)
	local a = x.new()
	local l = x.ally(a, "l", 0, 0)
	local c = x.ally(a, "c", 0, 1)
	local e = x.foe(a, "e", HOUND, dist, 1)
	enemy.onAttacked(e, l)
	return a, l, c, e
end
local function step(a: any, c: any, l: any, preset: string, rules: { string }?): boolean
	return auto.step(a, c, l, { preset = preset, rules = rules or {} }, 0.1)
end
local function target(a: any, c: any, l: any, preset: string, rules: { string }?): string?
	for _ = 1, 80 do
		step(a, c, l, preset, rules)
		if c.act then
			return c.act.target
		end
	end
	return nil
end
local function healer(a: any): { string }
	local log = {}
	a.heal = function(_, o, apply)
		if apply then
			table.insert(log, o.id)
			o.hp = o.maxHp
		end
		return true
	end
	return log
end

t.test("five presets and two rules", function()
	t.eq(#d.presets, 5)
	t.eq(d.MAX_RULES, 2)
end)
t.test("aggressive reaches 12 tiles, defensive 4", function()
	local a, l, c = setup(10)
	t.ok(not step(a, c, l, "Defensive"))
	t.ok(not step(a, c, l, "Support"))
	t.ok(step(a, c, l, "Aggressive"))
	t.ok(c.mover.x > 0)
	local b, l2, c2 = setup(13)
	t.ok(not step(b, c2, l2, "Aggressive"))
end)
t.test("no preset touches unaware or neutral creatures", function()
	local a = x.new()
	local l = x.ally(a, "l", 0, 0)
	local c = x.ally(a, "c", 0, 1)
	x.foe(a, "e", HOUND, 2, 0)
	x.foe(a, "d", "creature.fernback_deer", 1, 0)
	l.aim = "e"
	for _, p in d.presets do
		t.ok(not step(a, c, l, p.id, { "focus", "weakest" }), p.id)
		t.ok(not step(a, c, l, p.id, { "protect" }), p.id)
	end
end)
t.test("defensive blocks", function()
	local a, l, c, e = setup(1)
	e.focus = "c"
	e.act = { kind = "strike", target = "c" }
	step(a, c, l, "Defensive")
	t.ok(c.blocking)
end)
t.test("reviving", function()
	local a, l, c = setup(2)
	local o = x.ally(a, "o", 0, 0.5)
	actions.hurt(a, o, 500)
	step(a, c, l, "Aggressive")
	t.ok(c.helping == nil)
	c.act = nil
	step(a, c, l, "Support")
	t.eq(c.act.kind, "revive")
end)
t.test("support heals, then waits out its cooldown", function()
	local a, l, c = setup(5)
	local log = healer(a)
	l.hp = l.maxHp * 0.45
	t.ok(step(a, c, l, "Support"))
	t.listEq(log, { "l" })
	l.hp = l.maxHp * 0.2
	step(a, c, l, "Support")
	t.eq(#log, 1)
end)
t.test("cautious falls back", function()
	local a, l, c, e = setup(3)
	c.hp = c.maxHp * 0.35
	step(a, c, l, "Cautious")
	t.ok(actions.dist(c, e) > 3)
end)
t.test("stealthy avoids enemies watching it", function()
	local a, l, c, e = setup(5)
	e.focus = "c"
	t.ok(not step(a, c, l, "Stealthy"))
	e.focus = "l"
	t.ok(step(a, c, l, "Stealthy"))
	t.ok(not auto.shouldSneak(a, c))
	x.foe(a, "q", HOUND, 10, 5)
	t.ok(auto.shouldSneak(a, c))
end)
t.test("targeting rules", function()
	for _, case in { { "focus", "far" }, { "weakest", "far" }, { "protect", "far" } } do
		local a, l, c, e = setup(3)
		local far = x.foe(a, "far", HOUND, 6, 3)
		enemy.onAttacked(far, l)
		e.focus, far.hp, l.aim = "c", 1, "far"
		t.eq(target(a, c, l, "Defensive", { case[1] }), case[2], case[1])
	end
end)
t.test("rules run in order and skip what cannot act", function()
	local a, l, c = setup(5)
	local log = healer(a)
	l.hp, c.hp = l.maxHp * 0.35, c.maxHp * 0.2
	step(a, c, l, "Aggressive", { "focus", "heal_self" })
	t.listEq(log, { "c" })
	c.healCd = 0
	step(a, c, l, "Aggressive", { "heal_self", "heal_ally" })
	t.listEq(log, { "c", "l" })
	local b, l2, c2, e2 = setup(3)
	c2.hp = c2.maxHp * 0.2
	step(b, c2, l2, "Aggressive", { "heal_self", "flee" })
	t.ok(actions.dist(c2, e2) > 3)
end)

local function world(): (any, any, any)
	local st, a = k.world(2)
	return st, a, autonomy.install(st)
end
t.test("commands and save", function()
	local st, _, api = world()
	local function cmd(op: string, value: string?, slot: number?): (boolean, any, { any })
		return k.cmd(st, { type = "Behavior", member = "m2", op = op, value = value, slot = slot })
	end
	local _, _, out = k.cmd(st, { type = "RequestSheet", kind = "behavior" })
	t.eq(s.sheet(out).id, "m2")
	t.ok(cmd("preset", "Support"))
	t.ok(not cmd("preset", "Nope"))
	t.ok(cmd("rule", "focus", 1))
	t.ok(not cmd("rule", "focus", 2))
	t.ok(not cmd("rule", "flee", 3))
	t.ok(cmd("rule", "flee", 2))
	t.ok(cmd("work", "guard"))
	t.ok(cmd("block", nil, 3))
	t.ok(cmd("on"))
	local st2 = k.reload(st)
	local c = autonomy.install(st2).get("m2")
	t.eq(c.preset, "Support")
	t.listEq(c.rules, { "focus", "flee" })
	t.eq(c.work.guard, 1)
	t.eq(c.day, api.get("m2").day)
	t.ok(c.on)
	cmd("rule", nil, 1)
	t.listEq(api.get("m2").rules, { "flee" })
	t.eq(st.extra.sheets.providers.status("m2").stance, "Support")
end)
t.test("old stances map onto presets", function()
	local st, a = k.world(2)
	a.byId.m2.stance = "Guard"
	local st2, a2 = k.reload(st)
	t.eq(autonomy.install(st2).get("m2").preset, "Defensive")
	t.eq(a2.byId.m2.stance, "Balanced")
end)
t.test("bandages", function()
	local st, a = world()
	local inv = st.extra.world.inventories
	table.clear(inv.m1.items)
	table.clear(inv.m2.items)
	inventory.add(inv.m2, { def = d.heal.item, qty = 1 })
	local l, c = a.byId.m1, a.byId.m2
	l.hp = l.maxHp * 0.35
	t.ok(not a.heal(c, l, false), "keeps the last bandage")
	inventory.add(inv.m1, { def = d.heal.item, qty = 1 })
	t.ok(a.heal(c, l, true))
	t.near(l.hp, l.maxHp * 0.6, 1e-6)
	t.eq(inventory.count(inv.m2, d.heal.item), 0)
	contracts.provide(st, "survival", {
		fieldHeal = function()
			return true
		end,
	})
	t.ok(a.heal(c, l, false))
end)
t.test("live fight uses the preset and the leader's target", function()
	local st, a, api = world()
	api.get("m2").rules = { "focus" }
	local e = k.guard(st, "e1", 50.5, 54)
	enemy.onAttacked(e, a.byId.m1)
	t.ok(actions.strike(a, a.byId.m1, e, false, true))
	k.play(st, 0.2)
	t.eq(a.byId.m1.aim, "e1")
	k.play(st, 4)
	t.ok(a.byId.m2.mover.z > 51.5)
end)
t.test("stealthy members sneak by themselves", function()
	local st, a, api = world()
	api.get("m2").preset = "Stealthy"
	k.guard(st, "e1", 52.5, 37)
	k.play(st, 0.6)
	t.ok(a.byId.m2.mover.sneaking)
	local _, a2 = k.reload(st)
	t.ok(not a2.byId.m2.mover.sneaking, "not saved as a player choice")
	api.get("m2").preset = "Aggressive"
	k.play(st, 0.6)
	t.ok(not a.byId.m2.mover.sneaking)
end)
t.finish("autonomy_spec")
