--!strict
-- Tests for rng, ids and fixed_step (B002). Run: lune run tests/shared/core_spec

local t = require("./harness")
local rng = require("../../shared/core/rng")
local ids = require("../../shared/core/ids")
local fixed_step = require("../../shared/core/fixed_step")

t.test("rng is deterministic for the same seed and stream", function()
	local a = rng.newStream(12345, "combat")
	local b = rng.newStream(12345, "combat")
	for _ = 1, 1000 do
		t.eq(rng.nextU32(a), rng.nextU32(b))
	end
end)

t.test("rng streams and seeds differ", function()
	local a = rng.newStream(1, "combat")
	local b = rng.newStream(1, "loot")
	local c = rng.newStream(2, "combat")
	local sameStreams, sameSeeds = 0, 0
	for _ = 1, 20 do
		local va = rng.nextU32(a)
		if va == rng.nextU32(b) then
			sameStreams += 1
		end
		if va == rng.nextU32(c) then
			sameSeeds += 1
		end
	end
	t.eq(sameStreams, 0, "streams")
	t.eq(sameSeeds, 0, "seeds")
end)

t.test("rng outputs stay in range", function()
	local s = rng.newStream(99, "weather")
	local sum = 0
	local n = 20000
	for _ = 1, n do
		local f = rng.nextFloat(s)
		t.ok(f >= 0 and f < 1, "float range")
		sum += f
		local i = rng.nextInt(s, 3, 7)
		t.ok(i >= 3 and i <= 7 and i % 1 == 0, "int range")
	end
	t.near(sum / n, 0.5, 0.02, "mean")
end)

t.test("rng snapshot and restore continue the sequence", function()
	local streams = rng.newStreams(7)
	for _ = 1, 10 do
		rng.nextU32(streams.life)
	end
	local saved = rng.snapshot(streams)
	local expected = rng.nextU32(streams.life)
	local restored = rng.restore(saved)
	t.eq(rng.nextU32(restored.life), expected)
	t.eq(restored.life.calls, 11)
end)

t.test("ids allocate increasing IDs and never reuse", function()
	local state = ids.new()
	t.eq(ids.allocate(state), 1)
	t.eq(ids.allocate(state), 2)
	t.eq(state.next_id, 3)
	t.eq(ids.format("npc", 12), "npc_12")
end)

t.test("fixed step runs 10 steps per second", function()
	local acc = fixed_step.new()
	local total = 0
	for _ = 1, 60 do
		total += fixed_step.advance(acc, 1 / 60)
	end
	t.eq(total, 10)
end)

t.test("fixed step keeps the remainder", function()
	local acc = fixed_step.new()
	t.eq(fixed_step.advance(acc, 0.15), 1)
	t.near(fixed_step.alpha(acc), 0.5, 1e-6)
	t.eq(fixed_step.advance(acc, 0.05), 1)
end)

t.test("fixed step caps long stalls and counts drops", function()
	local acc = fixed_step.new()
	t.eq(fixed_step.advance(acc, 10), fixed_step.MAX_STEPS_PER_CALL)
	t.eq(acc.dropped, 95)
	t.eq(fixed_step.advance(acc, -1), 0)
	t.eq(fixed_step.advance(acc, 0 / 0), 0)
end)

t.finish("core_spec")
