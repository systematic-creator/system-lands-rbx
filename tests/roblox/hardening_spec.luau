--!strict
-- Foundation hardening: error boundaries, save recovery, remote checks, input and budgets.

local t = require("../shared/harness")
local f = require("../shared/fixture")
local savectx = require("./savectx")
local guard = require("../../shared/core/guard")
local budget = require("../../shared/core/budget")
local play = require("../../shared/api/play")
local session = require("../../shared/api/session")
local commands = require("../../shared/api/commands")
local overworld = require("../../shared/api/overworld")
local combat = require("../../shared/api/combat")
local serialize = require("../../shared/save/serialize")
local world = require("../../shared/sim/world")
local stream = require("../../shared/sim/stream")
local storage = require("../../roblox/server/storage")
local lock = require("../../roblox/server/lock")
local slots = require("../../roblox/server/slots")
local autosave = require("../../roblox/server/autosave")
local authority = require("../../roblox/server/authority")
local bindings = require("../../roblox/client/input/bindings")
local router = require("../../roblox/client/input/router")

local KEY = "SL_Worlds/w_" .. f.W1

local function boom()
	error("boom")
end

t.test("guard logs, merges and bounds errors", function()
	local g = guard.new()
	t.ok(not guard.call(g, "a", boom))
	guard.call(g, "a", boom)
	t.eq(#g.entries, 1)
	t.eq(g.entries[1].count, 2)
	for i = 1, 50 do
		guard.record(g, "a", "e" .. i)
	end
	t.eq(#g.entries, guard.MAX_ENTRIES)
	t.eq(guard.lines(g, 1)[1], "[a] e50")
end)

t.test("a system that keeps failing rests, then retries", function()
	local now = 0
	local g = guard.new(function()
		return now
	end)
	local calls = 0
	local function bad()
		calls += 1
		error("x")
	end
	for _ = 1, 100 do
		guard.frame(g, "s", bad)
	end
	t.eq(calls, guard.TRIP_AFTER)
	now += guard.REST_SECONDS
	t.ok(guard.frame(g, "s", function() end))
end)

t.test("one broken system does not stop the session", function()
	local s = session.new({
		registry = require("../../shared/data/tags"),
		tuning = require("../../shared/data/tuning"),
	})
	local st = (f.world())
	st.guard = guard.new()
	local ran = 0
	table.insert(st.hooks, boom)
	table.insert(st.hooks, function()
		ran += 1
	end)
	st.snapshotParts.bad = boom
	st.commands.Interact = boom
	s.play = st
	session.advance(s, 0.2)
	t.eq(ran, 2)
	t.eq(play.snapshot(st).bad, nil)
	t.eq(session.apply(s, { { type = "Interact" } })[1].type, "CommandRejected")
	t.eq(st.guard.total, 4)
end)

t.test("storage retries transient failures", function()
	local inner, ctl = storage.memory()
	local fails = 2
	ctl.fault = function()
		if fails > 0 then
			fails -= 1
			return "fail"
		end
		return nil
	end
	local waits = {}
	local s = storage.retrying(inner, 3, function(n)
		table.insert(waits, n)
	end)
	t.ok((s.update("a", "b", function()
		return 1
	end)))
	t.listEq(waits, { 0.5, 1 })
	fails = 9
	t.ok(not s.get("a", "b"))
end)

t.test("retried writes that already landed are harmless", function()
	local ctx, ctl = savectx.new()
	ctx.store = storage.retrying(ctx.store, 3, function() end)
	local n = 0
	ctl.fault = function(op)
		if op == "update" then
			n += 1
			return if n % 2 == 1 then "lost" else nil
		end
		return nil
	end
	local h = assert(slots.create(ctx, 1, 1, f.W1, "W", f.payload()))
	t.ok(lock.save(ctx, h, f.payload(), true))
	local h2 = assert(slots.open(ctx, 1, 1))
	t.ok(lock.save(ctx, h2, f.payload(), true))
	t.ok(slots.delete(ctx, 1, 1, f.W1))
	t.eq(ctl.data[KEY], nil)
end)

t.test("a throwing snapshot never wedges saving", function()
	local ctx, ctl = savectx.new()
	local h = assert(lock.create(ctx, f.W1, 1, f.payload()))
	local broken = true
	local a = autosave.new(ctx, h, function()
		if broken then
			error("bad state")
		end
		return f.payload()
	end, 180, 15, 3)
	t.ok(not autosave.now(a))
	t.ok(not a.saving)
	autosave.now(a)
	t.eq(a.due, ctl.time + 30)
	broken = false
	t.ok(autosave.close(a))
end)

t.test("a lost lock stops autosave", function()
	local ctx, ctl = savectx.new()
	local h = assert(lock.create(ctx, f.W1, 1, f.payload()))
	local a = autosave.new(ctx, h, f.payload, 180, 15, 3)
	local state = ""
	a.onState = function(s)
		state = s
	end
	ctl.time += 700
	assert(lock.acquire(ctx, f.W1, 1))
	autosave.now(a)
	t.eq(state, "lost")
	t.ok(a.lost)
end)

t.test("damaged headers and fallbacks", function()
	local ctx, ctl = savectx.new()
	local h = assert(lock.create(ctx, f.W1, 1, f.payload()))
	t.ok(lock.ensureBackup(ctx, h))
	lock.save(ctx, h, f.payload(), true)
	ctl.data[KEY .. "_premig"] = ctl.data[KEY .. "_backup"]
	ctl.data[KEY .. "_backup"] = "junk"
	ctl.data[KEY].schema = 0.5
	ctl.data[KEY].lock = { expires = "soon" }
	local _, kind = lock.acquire(ctx, f.W1, 1)
	t.eq(kind, "corrupt")
	t.ok(lock.restore(ctx, f.W1, 1))
	ctl.data[KEY].sessions = "many"
	local h2 = assert(lock.acquire(ctx, f.W1, 1))
	lock.save(ctx, h2, f.payload(), true)
	ctl.data[KEY].schema = 99
	t.ok(not lock.restore(ctx, f.W1, 1))
	ctl.data["SL_PlayerIndex/User_1"] = { version = 1, slots = { ["1"] = 5 } }
	t.eq((slots.read(ctx, 1)), nil)
end)

t.test("remote limits", function()
	t.ok(not commands.validate({ type = "UndoOrder", member = string.rep("a", 500) }))
	t.ok(not commands.validate({ type = "UndoOrder", member = { {} } }))
	t.ok(not commands.validate({ type = "Steer", dx = 0 / 0, dz = 0 }))
	local c = {}
	t.ok(authority.cooled(c, "SaveNow", 0))
	t.ok(not authority.cooled(c, "SaveNow", 1))
	t.ok(authority.cooled(c, "SaveNow", 3))
	t.ok(authority.cooled(c, "Steer", 3) and authority.cooled(c, "Steer", 3))
	t.eq(authority.claim("a", "b"), "a")
	t.eq(authority.trustedVisibility(false, 1), true)
	t.eq(authority.trustedVisibility(false, 10), false)
end)

t.test("input fallbacks", function()
	t.ok(bindings.isPad("Gamepad2") and not bindings.isPad("Keyboard"))
	t.eq(bindings.keyAction("menu", "Return"), "menuConfirm")
	t.eq(bindings.keyAction("menu", "V"), nil)
	t.eq(bindings.keyAction("direct", "M"), "gameMenu")
	for key in bindings.RESERVED do
		for _, map in
			{ bindings.direct, bindings.top, bindings.menu, bindings.keyboard, bindings.keyboardMenu }
		do
			t.eq(map[key], nil)
		end
	end
	local r = router.new(function()
		return "direct"
	end)
	local seen = ""
	r.onError = function(a)
		seen = a
	end
	router.on(r, "x", boom)
	t.ok(not router.fire(r, "x"))
	t.eq(seen, "x")
end)

t.test("streaming trims stray cells and prioritises the cell underneath", function()
	local st = overworld.new(play, 42)
	local w = st.extra.overworld.world
	local s = stream.new(w)
	local load = stream.update(s, { { 2, 6 } })
	world.cell(w, 15, 6)
	t.eq(stream.trim(s, { { 2, 6 } }), 1)
	table.insert(load, 1, table.remove(load, 1) :: string)
	t.listEq(stream.urgent(load, { { 2, 6 } }), { "2_6" })
	t.eq(world.key(-1, 3), "-1_3")
end)

t.test("budgets", function()
	t.eq((budget.memory("phone", 500)), "ok")
	t.eq((budget.memory("phone", 900)), "near")
	t.eq((budget.memory("phone", 1100)), "over")
	t.eq((budget.memory("console", 1100)), "ok")
	t.eq(#budget.server({ cells = 200, parts = 10, rigs = 60, luaKb = 10 }), 2)

	local st = overworld.new(play, 42)
	overworld.populate(st)
	serialize.attach(st, f.W1, 42)
	overworld.install(st)
	combat.install(st, overworld.start())
	local s = stream.new(st.extra.overworld.world)
	local out = {}
	st.commands.TestFight({ kind = "crowd" }, out)
	for i = 0, 12 do
		for _, m in st.party.members do
			m.mover.x, m.mover.z = (2 + i) * 32 + 16, 6 * 32 + 16
		end
		local anchors = overworld.anchors(st)
		local _, drop = stream.update(s, anchors)
		for _, k in drop do
			world.release(s.world, k)
		end
		for _ = 1, 12 do
			play.step(st, 0.1, out)
		end
		stream.trim(s, anchors)
	end
	local cells = 0
	for _ in s.world.cells do
		cells += 1
	end
	local snap = play.snapshot(st).combat
	t.listEq(
		budget.server({ cells = cells, parts = 0, rigs = snap.full + snap.reduced, luaKb = gcinfo() }),
		{}
	)
end)

t.finish("hardening_spec")
