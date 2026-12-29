--!strict
local t = require("../shared/harness")
local f = require("../shared/fixture")
local savectx = require("./savectx")
local lock = require("../../roblox/server/lock")
local storage = require("../../roblox/server/storage")

local KEY = "SL_Worlds/w_" .. f.W1

t.test("lock excludes a second session until expiry, then fences the old one", function()
	local ctx, ctl = savectx.new()
	local h = assert(lock.create(ctx, f.W1, 1, f.payload()))
	t.eq((lock.create(ctx, f.W1, 1, f.payload())), nil)
	local _, kind = lock.acquire(ctx, f.W1, 1)
	t.eq(kind, "locked")
	ctl.time += 180
	t.ok(lock.renew(ctx, h))
	ctl.time += 500
	t.eq((lock.acquire(ctx, f.W1, 1)), nil)
	ctl.time += 200
	local h2 = assert(lock.acquire(ctx, f.W1, 1))
	t.ok(not lock.save(ctx, h, f.payload()))
	t.ok(lock.save(ctx, h2, f.payload(), true))
	t.ok(lock.acquire(ctx, f.W1, 1))
end)

t.test("10 interrupted saves each leave a complete world", function()
	local ctx, ctl = savectx.new()
	local h = assert(lock.create(ctx, f.W1, 1, f.payload()))
	local committed = 0
	for i = 1, 10 do
		local p = f.payload()
		p.header.sim_seconds = i
		local mode = if i % 3 == 0 then "fail" elseif i % 3 == 1 then "lost" else "both"
		ctl.fault = function(op: string)
			if mode == "both" then
				return if op == "update" then "lost" else "fail"
			end
			return if op == "update" then mode else nil
		end
		local ok = lock.save(ctx, h, p)
		ctl.fault = nil
		if mode ~= "fail" then
			committed = i
		end
		t.eq(ok, mode == "lost")
		local got = assert(lock.inspect(ctx, "w_" .. f.W1, f.W1, 1))
		t.eq(got.header.sim_seconds, committed)
	end
	t.ok(lock.save(ctx, h, f.payload()))
end)

t.test("failed reads and incompatible saves write nothing", function()
	local ctx, ctl = savectx.new()
	local h = assert(lock.create(ctx, f.W1, 1, f.payload()))
	lock.save(ctx, h, f.payload(), true)
	local writes = ctl.writes
	ctl.fault = function()
		return "fail"
	end
	local _, kind = lock.acquire(ctx, f.W1, 1)
	t.eq(kind, "readfail")
	ctl.fault = nil
	local _, k2 = lock.acquire(ctx, f.W2, 1)
	t.eq(k2, "missing")
	ctl.data[KEY].schema = 9
	local _, k3 = lock.acquire(ctx, f.W1, 1)
	t.eq(k3, "incompatible")
	t.eq(ctl.writes, writes)
end)

t.test("migration keeps a protected backup", function()
	local ctx, ctl = savectx.new()
	local h = assert(lock.create(ctx, f.W1, 1, f.payload()))
	lock.save(ctx, h, f.payload(), true)
	ctl.data[KEY].schema = 0
	ctx.steps = {
		[0] = function(p: any)
			return p
		end,
	}
	t.ok(lock.acquire(ctx, f.W1, 1))
	t.eq(ctl.data[KEY].schema, 1)
	t.eq(ctl.data[KEY .. "_premig"].schema, 0)
end)

t.test("a damaged save can be restored from backup", function()
	local ctx, ctl = savectx.new()
	local h = assert(lock.create(ctx, f.W1, 1, f.payload()))
	t.ok(lock.backup(ctx, h))
	lock.save(ctx, h, f.payload(), true)
	ctl.data[KEY].payload = "garbage"
	local _, kind = lock.acquire(ctx, f.W1, 1)
	t.eq(kind, "corrupt")
	t.ok(lock.restore(ctx, f.W1, 1))
	t.ok(lock.acquire(ctx, f.W1, 1))
end)

t.test("datastore wrapper turns errors into results", function()
	local data = {}
	local ds = {
		GetAsync = function(_, k)
			if k == "bad" then
				error("x")
			end
			return data[k]
		end,
		UpdateAsync = function(_, k, fn)
			data[k] = fn(data[k])
			return data[k]
		end,
		RemoveAsync = function(_, k)
			data[k] = nil
		end,
	}
	local s = storage.datastore({
		GetDataStore = function()
			return ds
		end,
	}, function()
		return nil
	end)
	t.ok(s.update("s", "k", function()
		return 5
	end))
	local _, v = s.get("s", "k")
	t.eq(v, 5)
	t.ok(not s.get("s", "bad"))
	t.ok(s.remove("s", "k"))
end)

t.finish("storage_spec")
