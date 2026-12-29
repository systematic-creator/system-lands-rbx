--!strict
local t = require("./harness")
local x = require("./arena")
local actions = require("../../shared/sim/combat/actions")
local encounter = require("../../shared/sim/combat/encounter")
local enemy = require("../../shared/sim/ai/enemy")
local notice = require("../../shared/sim/stealth/notice")

t.test("a partial meter investigates", function()
	local a = x.new()
	local e = x.foe(a, "e", "tpl.npc.barkcutter", 0, 0)
	e.mover.facingX, e.mover.facingZ = 1, 0
	local p = x.ally(a, "p", 6, 0)
	for _ = 1, 100 do
		encounter.step(a, 0.1)
		if e.meter.state == "Investigating" then
			break
		end
	end
	t.eq(e.meter.state, "Investigating")
	p.mover.x, p.mover.z = -30, 0
	for _ = 1, 10 do
		encounter.step(a, 0.1)
	end
	t.ok(e.mover.x > 1)
end)
t.test("an attack alerts", function()
	local a = x.new()
	local e = x.foe(a, "e", "tpl.npc.barkcutter", 0, 0)
	e.mover.facingX, e.mover.facingZ = 1, 0
	local p = x.ally(a, "p", -1, 0)
	actions.strike(a, p, e, false, true)
	for _ = 1, 3 do
		encounter.step(a, 0.1)
	end
	t.eq(e.meter.state, "Alerted")
	t.eq(encounter.update(a), "start")
end)
t.test("telegraphs and one heavy per target", function()
	local a = x.new()
	local p = x.ally(a, "p", 0, 0)
	local e1 = x.foe(a, "e1", "tpl.npc.barkcutter", 1, 0)
	local e2 = x.foe(a, "e2", "tpl.npc.barkcutter", -1, 0)
	actions.strike(a, e1, p, true, false)
	actions.strike(a, e2, p, true, false)
	t.eq(e1.act.total, 1)
	t.ok(not e2.act.heavy)
	t.eq(e2.act.total, 0.6)
end)
t.test("enemies give up past the leash", function()
	local a = x.new()
	local e = x.foe(a, "e", "creature.greyroot_hound", 0, 0)
	local p = x.ally(a, "p", 18, 0)
	e.mover.x = 17
	enemy.onAttacked(e, p)
	enemy.perceive(a, e, 0.2)
	t.eq(e.meter.state, "Calm")
end)
t.test("at most 4 engaged", function()
	local a = x.new()
	x.ally(a, "p", 0, 0)
	for i = 1, 4 do
		notice.attacked(x.foe(a, "e" .. i, "creature.greyroot_hound", 2, i).meter, 0, 0)
	end
	local e = x.foe(a, "e5", "creature.greyroot_hound", 2, 0)
	actions.face(e, 0, 0)
	for _ = 1, 20 do
		enemy.perceive(a, e, 0.2)
	end
	t.ok(not notice.alert(e.meter))
end)
t.test("charger closes in", function()
	local a = x.new()
	local p = x.ally(a, "p", 0, 0)
	local e = x.foe(a, "e", "creature.mossbell", 4, 0)
	e.heavyCd = 0
	enemy.onAttacked(e, p)
	for _ = 1, 12 do
		encounter.step(a, 0.1)
	end
	t.ok(actions.dist(e, p) < 1.6)
end)
t.finish("enemy_spec")
