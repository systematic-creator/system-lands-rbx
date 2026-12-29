--!strict
local t = require("../shared/harness")
local f = require("../shared/fixture")
local savectx = require("./savectx")
local slots = require("../../roblox/server/slots")
local lock = require("../../roblox/server/lock")
local autosave = require("../../roblox/server/autosave")

local function wid(i: number): string
	return string.rep("w", 19) .. i
end

t.test("three independent worlds", function()
	local ctx = savectx.new()
	for i = 1, 3 do
		local p = f.payload()
		p.header.sim_seconds = i * 10
		local h = assert(slots.create(ctx, 1, i, wid(i), "W" .. i, p))
		lock.save(ctx, h, p, true)
	end
	t.eq((slots.create(ctx, 1, 4, wid(4), "W4", f.payload())), nil)
	t.eq((slots.create(ctx, 1, 1, wid(4), "W4", f.payload())), nil)
	for i = 1, 3 do
		local _, p = slots.open(ctx, 1, i)
		t.eq(p.header.sim_seconds, i * 10)
	end
	t.eq((slots.open(ctx, 2, 1)), nil)
	t.eq(slots.read(ctx, 1).last, 3)
end)

t.test("a failed read never creates a world", function()
	local ctx, ctl = savectx.new()
	ctl.fault = function(op: string)
		return if op == "get" then "fail" else nil
	end
	t.eq((slots.create(ctx, 1, 1, wid(1), "W", f.payload())), nil)
	t.eq(ctl.writes, 0)
end)

t.test("replacement keeps the old world if the swap fails", function()
	local ctx, ctl = savectx.new()
	local h = assert(slots.create(ctx, 1, 1, wid(1), "A", f.payload()))
	lock.release(ctx, h)
	ctl.fault = function(op: string, k: string)
		return if op == "update" and k == "User_1" then "fail" else nil
	end
	t.eq((slots.create(ctx, 1, 1, wid(2), "B", f.payload(), wid(1))), nil)
	ctl.fault = nil
	t.eq(slots.read(ctx, 1).slots["1"].world_id, wid(1))
	t.ok(slots.create(ctx, 1, 1, wid(3), "C", f.payload(), wid(1)))
	t.eq(ctl.data["SL_Worlds/w_" .. wid(1)], nil)
end)

t.test("delete needs the matching confirmation", function()
	local ctx, ctl = savectx.new()
	local h = assert(slots.create(ctx, 1, 1, wid(1), "A", f.payload()))
	t.ok(not slots.delete(ctx, 1, 1, wid(1)))
	lock.release(ctx, h)
	t.ok(not slots.delete(ctx, 1, 1, nil))
	t.ok(not slots.delete(ctx, 1, 1, wid(2)))
	t.ok(slots.delete(ctx, 1, 1, wid(1)))
	t.eq(ctl.data["SL_Worlds/w_" .. wid(1)], nil)
	t.eq(#slots.newWorldId(function()
		return 36
	end), 20)
end)

t.test("autosave timing, coalescing and backups", function()
	local ctx, ctl = savectx.new()
	local p = f.payload()
	local h = assert(lock.create(ctx, f.W1, 1, p))
	local a = autosave.new(ctx, h, function()
		return p
	end, 180, 15, 3)
	autosave.request(a)
	ctl.time += 10
	autosave.request(a)
	autosave.tick(a)
	t.eq(h.generation, 1)
	ctl.time += 5
	autosave.tick(a)
	t.eq(h.generation, 2)
	ctl.time += 180
	autosave.tick(a)
	t.eq(h.generation, 2)
	t.eq(ctl.data["SL_Worlds/w_" .. f.W1].lock.expires, ctl.time + 600)
	for i = 1, 3 do
		p.header.sim_seconds = i
		ctl.time += 180
		autosave.tick(a)
	end
	t.ok(ctl.data["SL_Worlds/w_" .. f.W1 .. "_backup"])
	local state = ""
	a.onState = function(s)
		state = s
	end
	ctl.fault = function()
		return "fail"
	end
	autosave.now(a)
	t.eq(state, "retry")
	autosave.now(a)
	t.eq(state, "warning")
	ctl.fault = nil
	t.ok(autosave.close(a))
	t.eq(ctl.data["SL_Worlds/w_" .. f.W1].lock, nil)
end)

t.finish("slots_spec")
