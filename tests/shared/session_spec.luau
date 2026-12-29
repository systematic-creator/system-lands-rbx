--!strict
-- Tests for session, commands and events (B006). Run: lune run tests/shared/session_spec

local t = require("./harness")
local session = require("../../shared/api/session")
local commands = require("../../shared/api/commands")
local registry = require("../../shared/data/tags")
local tuning = require("../../shared/data/tuning")

local function newSession(seed: number?)
	return session.new({ registry = registry, tuning = tuning }, { seed = seed, buildLabel = "S0 test" })
end

t.test("build info label includes the tag count", function()
	local s = newSession()
	local out = session.apply(s, { { type = "RequestBuildInfo" } })
	t.eq(#out, 1)
	t.eq(out[1].type, "BuildInfo")
	t.eq(out[1].tagTotal, 188)
	t.eq(out[1].tagActive, 149)
	t.ok(string.find(out[1].label, "188", 1, true) ~= nil, out[1].label)
	t.eq(out[1].studsPerTile, 4)
end)

t.test("invalid commands are rejected without changing state", function()
	local s = newSession()
	local out = session.apply(s, {
		{ type = "Nope" },
		"text",
		{ type = "AdvanceSteps", steps = 0 },
		{ type = "AdvanceSteps", steps = 2.5 },
		{ type = "AdvanceSteps", steps = 1, extra = true },
		{ type = "RequestBuildInfo", callback = print },
	})
	t.eq(#out, 6)
	for _, e in out do
		t.eq(e.type, "CommandRejected")
	end
	t.eq(s.steps, 0)
end)

t.test("command validation accepts well-formed commands", function()
	t.ok(commands.validate({ type = "RequestBuildInfo" }))
	t.ok(commands.validate({ type = "AdvanceSteps", steps = 10 }))
end)

t.test("steps advance simulation time at 10 Hz", function()
	local s = newSession()
	session.apply(s, { { type = "AdvanceSteps", steps = 25 } })
	t.near(s.simSeconds, 2.5, 1e-9)
	for _ = 1, 30 do
		session.advance(s, 1 / 30)
	end
	t.eq(s.steps, 35)
end)

t.test("same seed gives the same streams", function()
	local a = newSession(42)
	local b = newSession(42)
	t.eq(a.streams.combat.state, b.streams.combat.state)
end)

t.test("a broken registry refuses to start a session", function()
	local ok = pcall(
		session.new,
		{ registry = { schemaVersion = 1, families = {}, tags = { { id = "Bad" } } }, tuning = tuning },
		nil
	)
	t.ok(not ok)
end)

t.finish("session_spec")
