--!strict
local t = require("./harness")
local x = require("./arena")
local k = require("./sneaky")
local notice = require("../../shared/sim/stealth/notice")
local schedule = require("../../shared/sim/stealth/schedule")
local actions = require("../../shared/sim/combat/actions")

local function setup(): (any, any, any, any)
	local a, me, e = k.arena()
	local b = x.foe(a, "e2", k.C, 6.5, 0.5)
	local c = x.foe(a, "e3", k.C, -5.5, 0.5)
	c.group = "other"
	notice.attacked(e.meter, me.mover.x, me.mover.z)
	e.focus = me.id
	return a, me, e, b
end
t.test("a call reaches the same group after 1 s", function()
	local a, _, _, b = setup()
	k.run(a, 0.8)
	t.eq(b.meter.state, "Unaware")
	k.run(a, 0.4)
	t.ok(notice.alert(b.meter))
	t.eq(a.byId.e3.meter.state, "Unaware")
end)
t.test("stopping the caller prevents the call", function()
	local a, _, e, b = setup()
	k.run(a, 0.5)
	actions.fall(e, "surrendered")
	k.run(a, 1)
	t.eq(b.meter.state, "Unaware")
end)
t.test("rates and downgrade", function()
	t.eq(schedule.rate(10, false), 5)
	t.eq(schedule.rate(20, false), 2)
	t.eq(schedule.rate(40, false), 0)
	t.eq(schedule.rate(40, true), 5)
	t.eq(schedule.rate(5, false, "reduced"), 0)
	t.eq(schedule.rate(20, false, "full", 1), 1)
	local g = schedule.governor()
	for _ = 1, 35 do
		schedule.govern(g, 0.1, 1, 3)
	end
	t.eq(g.level, 2)
	for _ = 1, 110 do
		schedule.govern(g, 0.1, 0.1, 1)
	end
	t.eq(g.level, 0)
end)
t.test("at most four observers per step", function()
	local a = setup()
	for i = 1, 8 do
		x.foe(a, "n" .. i, k.C, i, 5)
	end
	local n = 0
	schedule.step(a, 0.5, function()
		n += 1
	end)
	t.eq(n, 4)
end)
t.finish("alerts_spec")
