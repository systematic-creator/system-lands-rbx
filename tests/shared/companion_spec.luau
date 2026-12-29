--!strict
local t = require("./harness")
local x = require("./arena")
local actions = require("../../shared/sim/combat/actions")
local companion = require("../../shared/sim/ai/companion")
local enemy = require("../../shared/sim/ai/enemy")
local targeting = require("../../shared/sim/ai/targeting")

local function setup(d: number): (any, any, any, any)
	local a = x.new()
	local l = x.ally(a, "l", 0, 0)
	local c = x.ally(a, "c", 0, 1)
	local e = x.foe(a, "e", "creature.greyroot_hound", d, 1)
	enemy.onAttacked(e, l)
	return a, l, c, e
end
t.test("balanced closes in and rolls", function()
	local a, l, c = setup(4)
	for _ = 1, 20 do
		companion.step(a, c, l, 0.1)
		if c.act then
			break
		end
	end
	t.ok(c.act and c.act.direct == false)
end)
t.test("stances", function()
	local a, l, c = setup(6)
	c.stance = "Passive"
	t.ok(not companion.step(a, c, l, 0.1))
	c.stance = "Guard"
	t.ok(not companion.step(a, c, l, 0.1))
	c.stance = "Hold"
	t.ok(companion.step(a, c, l, 0.1))
	t.eq(c.mover.x, 0)
	t.ok(companion.validStance("Keep distance") and not companion.validStance("x"))
	local b, l2, c2, e2 = setup(2)
	c2.stance = "Keep distance"
	c2.cooldown = 0.8
	companion.step(b, c2, l2, 0.1)
	t.ok(actions.dist(c2, e2) > 2)
end)
t.test("ignores unaware and neutral creatures", function()
	local a = x.new()
	local l = x.ally(a, "l", 0, 0)
	x.foe(a, "e", "creature.greyroot_hound", 2, 0)
	local d = x.foe(a, "d", "creature.fernback_deer", 1, 0)
	t.ok(not companion.step(a, l, l, 0.1))
	t.ok(not actions.canTarget(l, d))
end)
t.test("revive comes first", function()
	local a, l, c = setup(2)
	actions.hurt(a, l, 500)
	companion.step(a, c, l, 0.1)
	t.eq(c.act.kind, "revive")
	for _ = 1, 20 do
		actions.step(a, c, 0.1)
	end
	t.eq(l.state, "up")
	t.eq(l.hp, 25)
end)
t.test("assist prefers the foe in front", function()
	local a = x.new()
	local l = x.ally(a, "l", 0, 0)
	l.mover.facingX, l.mover.facingZ = 1, 0
	x.foe(a, "back", "creature.greyroot_hound", -1, 0)
	x.foe(a, "front", "creature.greyroot_hound", 1.4, 0)
	t.eq(targeting.assist(a, l, 180).id, "front")
end)
t.finish("companion_spec")
