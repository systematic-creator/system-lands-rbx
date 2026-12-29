--!strict
-- Three-slot player index (B021, spec 3.17, R41 section 4).

local storage = require("./storage")
local lock = require("./lock")

local slots = {}
slots.COUNT = 3

local function key(user: number): string
	return "User_" .. tostring(user)
end

local function valid(n: any): boolean
	return type(n) == "number" and n % 1 == 0 and n >= 1 and n <= slots.COUNT
end

-- 20 lowercase characters from a caller-supplied source of integers in 1..36.
function slots.newWorldId(pick: () -> number): string
	local chars = "abcdefghijklmnopqrstuvwxyz0123456789"
	local out = {}
	for i = 1, 20 do
		local c = pick()
		out[i] = string.sub(chars, c, c)
	end
	return table.concat(out)
end

local function normalize(v: any): any
	if v == nil then
		return { version = 1, slots = {} }
	end
	if type(v) ~= "table" or v.version ~= 1 or type(v.slots) ~= "table" then
		return nil
	end
	for _, e in v.slots do
		if
			type(e) ~= "table"
			or type(e.world_id) ~= "string"
			or #e.world_id ~= 20
			or not string.match(e.world_id, "^[a-z0-9]+$")
		then
			return nil
		end
		if type(e.name) ~= "string" then
			e.name = "World"
		end
		if type(e.saved) ~= "number" then
			e.saved = 0
		end
	end
	if v.last ~= nil and not valid(v.last) then
		v.last = nil
	end
	return v
end

function slots.read(ctx: lock.Ctx, user: number): (any, string?)
	local ok, v = ctx.store.get(storage.INDEX, key(user))
	if not ok then
		return nil, "Could not read your worlds. Try again."
	end
	local idx = normalize(v)
	if not idx then
		return nil, "Your world list can't be read by this version."
	end
	return idx, nil
end

local function edit(ctx: lock.Ctx, user: number, fn: (any) -> boolean): boolean
	local applied = false
	local ok = ctx.store.update(storage.INDEX, key(user), function(old)
		local idx = normalize(old)
		applied = idx ~= nil and fn(idx)
		return if applied then idx else nil
	end)
	return ok and applied
end

-- Creates a world in slot n. Replacing needs `replaceId`, the world the player confirmed replacing.
-- The new world is written before the slot switches, so a failure keeps the old one.
function slots.create(
	ctx: lock.Ctx,
	user: number,
	n: number,
	worldId: string,
	name: string,
	payload: any,
	replaceId: string?
): (lock.Handle?, string?)
	if not valid(n) then
		return nil, "No such slot"
	end
	local idx, err = slots.read(ctx, user)
	if not idx then
		return nil, err
	end
	local k = tostring(n)
	local old = idx.slots[k]
	local oldId = old and old.world_id
	if oldId ~= replaceId then
		return nil, if oldId then "That slot is in use" else "That slot changed"
	end
	local h, why = lock.create(ctx, worldId, user, payload)
	if not h then
		return nil, why
	end
	local entry = {
		state = "ready",
		world_id = worldId,
		name = name,
		saved = ctx.now(),
		region = "region.valewood",
		schema = ctx.schema.VERSION,
	}
	local done = edit(ctx, user, function(i)
		local cur = i.slots[k]
		if cur and cur.world_id == worldId then
			return true
		end
		if (cur and cur.world_id) ~= oldId then
			return false
		end
		i.slots[k] = entry
		i.last = n
		return true
	end)
	if not done then
		local again = slots.read(ctx, user)
		if not again then
			return nil, "Could not confirm the new world. Try again."
		end
		if not (again.slots[k] and again.slots[k].world_id == worldId) then
			lock.release(ctx, h)
			lock.delete(ctx, worldId)
			return nil, "Could not create the world"
		end
	end
	if oldId then
		lock.delete(ctx, oldId)
	end
	return h, nil
end

function slots.open(ctx: lock.Ctx, user: number, n: number): (lock.Handle?, any, string?)
	local idx, err = slots.read(ctx, user)
	if not idx then
		return nil, "readfail", err
	end
	local e = valid(n) and idx.slots[tostring(n)]
	if not e then
		return nil, "missing", "That slot is empty"
	end
	local h, payload, why = lock.acquire(ctx, e.world_id, user)
	if h then
		edit(ctx, user, function(i)
			i.last = n
			return true
		end)
	end
	return h, payload, why
end

function slots.touch(ctx: lock.Ctx, h: lock.Handle, n: number)
	edit(ctx, h.owner, function(i)
		local e = i.slots[tostring(n)]
		if not e or e.world_id ~= h.worldId then
			return false
		end
		e.saved = ctx.now()
		return true
	end)
end

-- Deletes only when `confirmId` names the world in that slot.
function slots.delete(ctx: lock.Ctx, user: number, n: number, confirmId: string?): (boolean, string?)
	if not valid(n) or not confirmId then
		return false, "Deletion needs confirmation"
	end
	local ok, root = ctx.store.get(storage.WORLDS, "w_" .. confirmId)
	if not ok then
		return false, "Could not reach the save. Try again."
	end
	if
		type(root) == "table"
		and type(root.lock) == "table"
		and type(root.lock.expires) == "number"
		and root.lock.expires > ctx.now()
	then
		return false, "This world is open in another session"
	end
	local tried = false
	local done = edit(ctx, user, function(i)
		local e = i.slots[tostring(n)]
		if not e or e.world_id ~= confirmId then
			return false
		end
		tried = true
		i.slots[tostring(n)] = nil
		if i.last == n then
			i.last = nil
		end
		return true
	end)
	if not done and tried then
		local again = slots.read(ctx, user)
		local left = again and again.slots[tostring(n)]
		done = again ~= nil and (left == nil or left.world_id ~= confirmId)
	end
	if not done then
		return false, "Could not delete the world"
	end
	lock.delete(ctx, confirmId)
	return true, nil
end

return slots
