--!strict
-- Storage adapter (B020). One interface over Roblox DataStores and an in-memory store for tests.
-- get(store, key) -> (ok, value); update(store, key, fn) -> (ok, value); remove(store, key) -> ok.
-- An update function returning nil cancels the write.

export type Store = {
	get: (store: string, key: string) -> (boolean, any),
	update: (store: string, key: string, fn: (any) -> any) -> (boolean, any),
	remove: (store: string, key: string) -> boolean,
}

local storage = {}

storage.INDEX = "SL_PlayerIndex"
storage.WORLDS = "SL_Worlds"

local function copy(v: any): any
	if type(v) ~= "table" then
		return v
	end
	local t = {}
	for k, x in v do
		t[k] = copy(x)
	end
	return t
end
storage.copy = copy

-- In-memory store. `fault(op, key)` may return "fail" (nothing happens) or "lost" (the write lands but reports failure).
function storage.memory(): (Store, any)
	local data: { [string]: any } = {}
	local ctl: any = { data = data, fault = nil, writes = 0 }
	local function fault(op: string, key: string): string?
		return if ctl.fault then ctl.fault(op, key) else nil
	end
	local s: Store = {
		get = function(store, key)
			if fault("get", key) then
				return false, "read failed"
			end
			return true, copy(data[store .. "/" .. key])
		end,
		update = function(store, key, fn)
			local f = fault("update", key)
			if f == "fail" then
				return false, "write failed"
			end
			local k = store .. "/" .. key
			local v = fn(copy(data[k]))
			if v ~= nil then
				data[k] = copy(v)
				ctl.writes += 1
			end
			if f == "lost" then
				return false, "write timed out"
			end
			return true, copy(v)
		end,
		remove = function(store, key)
			if fault("remove", key) then
				return false
			end
			data[store .. "/" .. key] = nil
			return true
		end,
	}
	return s, ctl
end

-- Wraps a DataStoreService. `newOptions` returns a DataStoreGetOptions with the cache off.
function storage.datastore(service: any, newOptions: () -> any): Store
	local stores: { [string]: any } = {}
	local function ds(name: string): any
		if not stores[name] then
			stores[name] = service:GetDataStore(name)
		end
		return stores[name]
	end
	return {
		get = function(store, key)
			return pcall(function()
				return (ds(store):GetAsync(key, newOptions()))
			end)
		end,
		update = function(store, key, fn)
			return pcall(function()
				return (ds(store):UpdateAsync(key, function(old)
					return fn(old)
				end))
			end)
		end,
		remove = function(store, key)
			local ok = pcall(function()
				ds(store):RemoveAsync(key)
			end)
			return ok
		end,
	}
end

-- Retries failed calls with growing delays. Update transforms must be safe to run twice,
-- because a write that reported failure may still have landed.
function storage.retrying(
	inner: Store,
	attempts: number,
	wait: (number) -> (),
	onError: ((string) -> ())?
): Store
	local function pause(i: number, op: string, err: any)
		if onError then
			onError(op .. " failed: " .. tostring(err))
		end
		if i < attempts then
			wait(0.5 * 2 ^ (i - 1))
		end
	end
	return {
		get = function(store, key)
			local ok, v = false, nil
			for i = 1, attempts do
				ok, v = inner.get(store, key)
				if ok then
					break
				end
				pause(i, "read", v)
			end
			return ok, v
		end,
		update = function(store, key, fn)
			local ok, v = false, nil
			for i = 1, attempts do
				ok, v = inner.update(store, key, fn)
				if ok then
					break
				end
				pause(i, "write", v)
			end
			return ok, v
		end,
		remove = function(store, key)
			for i = 1, attempts do
				if inner.remove(store, key) then
					return true
				end
				pause(i, "remove", key)
			end
			return false
		end,
	}
end

return storage
