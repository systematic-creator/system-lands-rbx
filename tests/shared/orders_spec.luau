--!strict
-- Tests for orders, following and the S1 session flow (B009).

local t = require("./harness")
local orders = require("../../shared/sim/orders")
local follow = require("../../shared/sim/follow")
local movement = require("../../shared/sim/movement")
local party = require("../../shared/sim/party")
local play = require("../../shared/api/play")
local session = require("../../shared/api/session")
local registry = require("../../shared/data/tags")
local tuning = require("../../shared/data/tuning")

local function road(x: number, z: number): string
	return if x >= 0 and z >= 0 and x < 64 and z < 64 then "ROAD_OPEN" else "BLOCKED_OBSTACLE"
end

local function setup()
	local s = session.new({ registry = registry, tuning = tuning })
	local st = play.new(road)
	party.add(st.party, "a", "A", 10.5, 10.5)
	party.add(st.party, "b", "B", 9.5, 12)
	party.add(st.party, "c", "C", 11.5, 12)
	party.control(st.party, "a")
	s.play = st
	return s, st
end

local function run(s: session.Session, seconds: number)
	local out = {}
	for _ = 1, math.floor(seconds * 10 + 0.5) do
		for _, e in session.advance(s, 0.1) do
			table.insert(out, e)
		end
	end
	return out
end

t.test("queue holds four orders", function()
	local q = orders.new()
	for _ = 1, 4 do
		t.ok(orders.push(q, { kind = "Hold", started = false }))
	end
	t.ok(not orders.push(q, { kind = "Hold", started = false }))
	t.ok(orders.undo(q) ~= nil)
	t.eq(orders.count(q), 3)
	t.ok(not orders.push(q, { kind = "Dance", started = false }))
end)

t.test("party holds three people", function()
	local _, st = setup()
	t.ok(not pcall(party.add, st.party, "d", "D", 1, 1))
end)

t.test("20 view switches keep positions and top-down keeps running", function()
	local s, st = setup()
	for i = 1, 20 do
		session.apply(s, { { type = "SetControl", member = if i % 2 == 0 then "a" else nil } })
	end
	t.eq(st.party.byId.a.mover.x, 10.5)
	t.eq(st.party.byId.b.mover.z, 12)
	session.apply(s, { { type = "SetControl" } })
	run(s, 1)
	t.near(st.clock.elapsed, 1, 1e-6)
end)

t.test("60 s pause freezes everything and plans start on resume", function()
	local s, st = setup()
	session.apply(s, {
		{ type = "SetControl" },
		{ type = "TogglePause" },
		{ type = "IssueOrder", member = "b", kind = "Move", x = 20.5, z = 12, append = true },
	})
	run(s, 60)
	t.eq(st.clock.elapsed, 0)
	t.eq(s.steps, 0)
	t.eq(st.party.byId.b.mover.x, 9.5)
	session.apply(s, { { type = "TogglePause" } })
	local out = run(s, 5)
	t.near(st.party.byId.b.mover.x, 20.5, 1e-6)
	t.eq(out[1].type, "OrderDone")
	t.ok(st.party.byId.b.holding)
end)

t.test("returning to direct control resumes and keeps unstarted orders", function()
	local s, st = setup()
	session.apply(s, {
		{ type = "SetControl" },
		{ type = "TogglePause" },
		{ type = "IssueOrder", member = "a", kind = "Move", x = 20.5, z = 10.5 },
		{ type = "SetControl", member = "a" },
	})
	t.eq(st.clock.speed, 1)
	run(s, 1)
	t.eq(st.party.byId.a.mover.x, 10.5)
	t.eq(#st.party.byId.a.queue.items, 1)
	session.apply(s, { { type = "SetControl" } })
	run(s, 5)
	t.near(st.party.byId.a.mover.x, 20.5, 1e-6)
end)

t.test("faster speeds run more steps", function()
	local s, st = setup()
	session.apply(s, { { type = "SetSpeed", speed = 5 } })
	run(s, 1)
	t.near(st.clock.elapsed, 5, 1e-6)
	t.eq(session.apply(s, { { type = "SetSpeed", speed = 3 } })[1].type, "CommandRejected")
end)

t.test("bad orders are rejected", function()
	local s = setup()
	for _, cmd in
		{
			{ type = "IssueOrder", member = "a", kind = "Move", x = 100, z = 1 },
			{ type = "IssueOrder", member = "zz", kind = "Hold" },
			{ type = "IssueOrder", member = "a", kind = "Attack" },
			{ type = "IssueOrder", member = "a", kind = "Move" },
		} :: { any }
	do
		t.eq(session.apply(s, { cmd })[1].type, "CommandRejected")
	end
end)

t.test("group order respects the slowest member", function()
	local s, st = setup()
	st.party.byId.c.mover.loadMult = 0.5
	session.apply(s, {
		{ type = "SetControl" },
		{ type = "IssueOrder", member = "all", kind = "Move", x = 10.5, z = 40.5 },
	})
	run(s, 2)
	t.near(st.party.byId.a.mover.z, 13.5, 1e-6)
end)

t.test("followers keep up with the leader", function()
	local s, st = setup()
	session.apply(s, { { type = "Steer", dx = 1, dz = 0 } })
	run(s, 5)
	session.apply(s, { { type = "Steer", dx = 0, dz = 0 } })
	run(s, 3)
	local a, b = st.party.byId.a.mover, st.party.byId.b.mover
	t.near(a.x, 25.5, 1e-6)
	t.ok(movement.distance(a.x, a.z, b.x, b.z) < 3.5)
end)

t.test("stuck follower repaths at 5 s and rejoins at 15 s only off screen", function()
	local leader, m = movement.new(30, 30), movement.new(10, 10)
	local none = function(): { movement.Point }?
		return nil
	end
	local f = follow.new()
	local repaths = 0
	for _ = 1, 200 do
		local r = follow.step(f, m, leader, 1, road, none, 0.1, false, true)
		if r == "repath" then
			repaths += 1
		end
		t.ok(r ~= "rejoin")
	end
	t.ok(repaths >= 3)
	t.ok(follow.step(f, m, leader, 1, road, none, 0.1, true, false) ~= "rejoin")
	t.eq(follow.step(f, m, leader, 1, road, none, 0.1, false, false), "rejoin")
	t.ok(movement.distance(m.x, m.z, 30, 30) < 3)
end)

t.test("snapshot is plain data", function()
	local _, st = setup()
	local snap = play.snapshot(st)
	t.eq(#snap.members, 3)
	t.eq(snap.controlled, "a")
end)

t.finish("orders_spec")
