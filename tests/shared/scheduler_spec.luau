--!strict
-- Tests for the tuning table and scheduler (B003). Run: lune run tests/shared/scheduler_spec

local t = require("./harness")
local scheduler = require("../../shared/core/scheduler")
local tune = require("../../shared/core/tune")
local tuning = require("../../shared/data/tuning")

t.test("scheduler returns due events in time then insertion order", function()
	local s = scheduler.new()
	scheduler.schedule(s, 5, "late")
	scheduler.schedule(s, 1, "first")
	scheduler.schedule(s, 2, "tie_a")
	scheduler.schedule(s, 2, "tie_b")
	local due = scheduler.popDue(s, 2)
	local kinds = {}
	for _, e in due do
		table.insert(kinds, e.kind)
	end
	t.listEq(kinds, { "first", "tie_a", "tie_b" })
	t.eq(scheduler.pending(s), 1)
	t.eq(#scheduler.popDue(s, 4), 0)
	t.eq(scheduler.popDue(s, 5)[1].kind, "late")
end)

t.test("scheduler cancel skips the event", function()
	local s = scheduler.new()
	local id = scheduler.schedule(s, 1, "gone")
	scheduler.schedule(s, 1, "kept")
	t.ok(scheduler.cancel(s, id))
	t.ok(not scheduler.cancel(s, id), "second cancel")
	local due = scheduler.popDue(s, 1)
	t.eq(#due, 1)
	t.eq(due[1].kind, "kept")
end)

t.test("tuning defaults match the spec", function()
	t.eq(tune.number(tuning, "studs_per_tile"), 4)
	t.eq(tune.number(tuning, "cell_tiles"), 32)
	t.eq(tune.number(tuning, "valewood_cells_x"), 20)
	t.eq(tune.number(tuning, "valewood_cells_z"), 12)
	t.eq(tune.number(tuning, "fixed_step_hz"), 10)
	t.eq(tune.number(tuning, "phone_target_fps"), 30)
	t.eq(tune.number(tuning, "xbox_target_fps"), 60)
end)

t.test("tuning overrides are checked", function()
	local changed = tune.withOverrides(tuning, { studs_per_tile = 5 })
	t.eq(changed.studs_per_tile, 5)
	t.eq(tuning.studs_per_tile, 4, "original unchanged")
	t.ok(not pcall(tune.withOverrides, tuning, { typo_key = 1 }), "unknown key rejected")
	t.ok(not pcall(tune.withOverrides, tuning, { studs_per_tile = "4" }), "wrong type rejected")
	t.ok(not pcall(tune.number, tuning, "missing"), "missing key rejected")
end)

t.finish("scheduler_spec")
