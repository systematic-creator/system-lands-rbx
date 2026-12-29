--!strict
-- Tests for the pure parts of S4 replication, authority, pooling and prediction (B035, B036).
local t = require("../shared/harness")
local authority = require("../../roblox/server/authority")
local replicate = require("../../roblox/server/replicate")
local rigpool = require("../../roblox/server/rigpool")
local predict = require("../../roblox/client/predict")
local bindings = require("../../roblox/client/input/bindings")

t.test("authority limits commands", function()
	local g = authority.new(20)
	for _ = 1, 20 do
		t.ok(authority.allow(g, "p", 0))
	end
	t.ok(not authority.allow(g, "p", 0.5))
	t.ok(authority.allow(g, "p", 1))
	t.ok(not authority.mayPlay(true, true, "AdvanceSteps"))
	t.ok(not authority.mayPlay(false, true, "Attack"))
end)
t.test("replication hides and throttles", function()
	local c = replicate.new()
	local function snap(x: number): any
		return replicate.filter(c, {
			combat = {
				foes = {
					{ id = "a", x = x, state = "up", far = true },
					{ id = "b", x = x, state = "up", notice = "Alerted" },
					{ id = "h", x = x, state = "up", hidden = true },
				},
			},
		}).combat.foes
	end
	t.eq(#snap(1), 2)
	local s = snap(2)
	t.eq(s[1].x, 1)
	t.eq(s[2].x, 2)
	local ev = replicate.events(
		{ { type = "Hit", id = "h", target = "a" }, { type = "Notice" } },
		{ byId = { h = { hidden = true } } }
	)
	t.eq(#ev, 1)
end)
t.test("rig pool recycles within caps", function()
	local nop = function(_a: any, _b: any?) end
	local p = rigpool.new(3, function()
		return {}
	end, nop, nop)
	t.eq(rigpool.sync(p, { "a", "b", "c", "d" }), 1)
	t.eq(rigpool.sync(p, { "a", "b", "c", "d" }), 0)
	rigpool.sync(p, { "x", "y" })
	t.eq(p.made, 3)
end)
t.test("prediction stays bounded", function()
	local s = predict.new()
	local ox = 0
	for _ = 1, 60 do
		ox = predict.step(s, 1, 0, 20, true, 1 / 60)
	end
	t.ok(ox > 0 and ox <= predict.MAX)
	for _ = 1, 60 do
		ox = predict.step(s, 0, 0, 3, false, 1 / 60)
	end
	t.ok(ox < 0.01)
	t.eq(bindings.action("direct", "ButtonX"), "attackDown")
end)
t.finish("replication_spec")
