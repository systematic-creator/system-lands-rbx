--!strict
-- Session lock and guarded world writes (B020, spec 3.17, R21 section 7).

local storage = require("./storage")

export type Ctx = {
	store: storage.Store,
	codec: any,
	envelope: any,
	migrate: any,
	schema: any,
	index: any,
	now: () -> number,
	job: string,
	token: () -> string,
	lease: number,
	steps: any?,
}

export type Handle = { worldId: string, owner: number, token: string, counter: number, generation: number }

local lock = {}
local W = storage.WORLDS

function lock.held(root: any, h: Handle): boolean
	return type(root) == "table"
		and type(root.lock) == "table"
		and root.lock.token == h.token
		and root.lock.counter == h.counter
end

local function busy(root: any, now: number): boolean
	return type(root.lock) == "table" and type(root.lock.expires) == "number" and root.lock.expires > now
end

lock.LOST = "This world was opened somewhere else"

local function num(v: any): number?
	return if type(v) == "number" and v == v then v else nil
end

-- Writes a brand-new world. Never overwrites an existing key.
function lock.create(ctx: Ctx, worldId: string, owner: number, payload: any): (Handle?, string?)
	local ok, why = ctx.schema.validate(payload, ctx.index)
	if not ok then
		return nil, why
	end
	local h: Handle = { worldId = worldId, owner = owner, token = ctx.token(), counter = 1, generation = 1 }
	local l = { job = ctx.job, token = h.token, counter = 1, expires = ctx.now() + ctx.lease }
	local root, err = ctx.envelope.pack(worldId, owner, 1, payload, l)
	if not root then
		return nil, err
	end
	local key = ctx.envelope.key(worldId)
	local existed = false
	local done = ctx.store.update(W, key, function(old)
		existed = old ~= nil and not lock.held(old, h)
		return if old == nil then root else nil
	end)
	if not done then
		local read, cur = ctx.store.get(W, key)
		if read and lock.held(cur, h) then
			return h, nil
		end
		return nil, "Could not save the new world"
	end
	if existed then
		return nil, "World already exists"
	end
	return h, nil
end

-- Reads and validates without writing. Returns payload, root, changed; or nil, kind, reason.
function lock.inspect(ctx: Ctx, key: string, worldId: string, owner: number): (any, any, any)
	local ok, root = ctx.store.get(W, key)
	if not ok then
		return nil, "readfail", "Could not read the save. Try again."
	end
	if root == nil then
		return nil, "missing", "Save not found"
	end
	local kind, why = ctx.envelope.check(root, worldId, owner)
	if kind then
		return nil, kind, why
	end
	if root.schema < 0 or root.schema % 1 ~= 0 then
		return nil, "corrupt", "damaged save header"
	end
	local p, k2, why2 = ctx.envelope.unpack(root, function(k: string)
		return ctx.store.get(W, k)
	end)
	if not p then
		return nil, k2, why2
	end
	local ran, prepared, changed = pcall(ctx.migrate.prepare, p, root.schema, ctx.index, ctx.steps)
	if not ran then
		prepared, changed = nil, "damaged save data"
	end
	if not prepared then
		return nil, "incompatible", "This save can't be loaded: " .. tostring(changed)
	end
	return prepared, root, changed
end

local function commit(ctx: Ctx, h: Handle, payload: any, release: boolean): (boolean, any)
	local ok, why = ctx.schema.validate(payload, ctx.index)
	if not ok then
		return false, why
	end
	local gen = h.generation + 1
	local l = if release
		then nil
		else { job = ctx.job, token = h.token, counter = h.counter, expires = ctx.now() + ctx.lease }
	local root, size = ctx.envelope.pack(h.worldId, h.owner, gen, payload, l)
	if not root then
		return false, size
	end
	root.sessions = h.counter
	root.writer = h.token
	local key = ctx.envelope.key(h.worldId)
	local refused = false
	local done = ctx.store.update(W, key, function(old)
		-- A closing save that landed without confirmation is already done.
		if
			release
			and type(old) == "table"
			and old.lock == nil
			and old.writer == h.token
			and old.sessions == h.counter
		then
			refused = false
			gen = old.generation
			return nil
		end
		-- An earlier write of ours may have landed without confirmation; build on it.
		refused = not (lock.held(old, h) and (old.generation == h.generation or old.writer == h.token))
		if refused then
			return nil
		end
		root.generation = old.generation + 1
		gen = root.generation
		return root
	end)
	if not done then
		local read, cur = ctx.store.get(W, key)
		if
			not (
				read
				and type(cur) == "table"
				and cur.generation == gen
				and cur.writer == h.token
				and cur.checksum == root.checksum
			)
		then
			return false, "Save failed"
		end
	elseif refused then
		return false, lock.LOST
	end
	h.generation = gen
	return true, size
end

function lock.save(ctx: Ctx, h: Handle, payload: any, release: boolean?): (boolean, any)
	return commit(ctx, h, payload, release == true)
end

local function touch(ctx: Ctx, h: Handle, release: boolean): (boolean, boolean)
	local refused = false
	local done = ctx.store.update(W, ctx.envelope.key(h.worldId), function(old)
		refused = not lock.held(old, h)
		if refused then
			return nil
		end
		if release then
			old.lock = nil
		else
			old.lock.expires = ctx.now() + ctx.lease
		end
		return old
	end)
	return done and not refused, done and refused
end

function lock.renew(ctx: Ctx, h: Handle): (boolean, boolean)
	return touch(ctx, h, false)
end

function lock.release(ctx: Ctx, h: Handle): boolean
	return (touch(ctx, h, true))
end

-- Validates first, then takes the lock. Returns handle and payload, or nil, kind and reason.
function lock.acquire(ctx: Ctx, worldId: string, owner: number): (Handle?, any, string?)
	local key = ctx.envelope.key(worldId)
	local payload, root, changed = lock.inspect(ctx, key, worldId, owner)
	if not payload then
		return nil, root, changed
	end
	if busy(root, ctx.now()) then
		return nil, "locked", "This world is open in another session. Try again in a few minutes."
	end
	local counter = (num(root.sessions) or (type(root.lock) == "table" and num(root.lock.counter)) or 1) + 1
	local h: Handle = {
		worldId = worldId,
		owner = owner,
		token = ctx.token(),
		counter = counter,
		generation = root.generation,
	}
	local refused = false
	local done = ctx.store.update(W, key, function(old)
		if lock.held(old, h) then
			refused = false
			return nil
		end
		refused = type(old) ~= "table" or old.generation ~= root.generation or busy(old, ctx.now())
		if refused then
			return nil
		end
		old.lock = { job = ctx.job, token = h.token, counter = counter, expires = ctx.now() + ctx.lease }
		old.sessions = counter
		return old
	end)
	if not done then
		local read, cur = ctx.store.get(W, key)
		done, refused = read and lock.held(cur, h), false
	end
	if not done or refused then
		return nil, "locked", "Could not open this world. Try again."
	end
	if root.schema ~= ctx.schema.VERSION then
		local backup = storage.copy(root)
		backup.lock = nil
		local saved = ctx.store.update(W, ctx.envelope.key(worldId, "premig"), function()
			return backup
		end)
		if not saved or not commit(ctx, h, payload, false) then
			lock.release(ctx, h)
			return nil, "readfail", "Could not update this save. It was left unchanged."
		end
	end
	return h, payload, nil
end

-- Copies the current committed root to the backup key.
function lock.backup(ctx: Ctx, h: Handle): boolean
	local ok, root = ctx.store.get(W, ctx.envelope.key(h.worldId))
	if not ok or not lock.held(root, h) then
		return false
	end
	root.lock = nil
	return (ctx.store.update(W, ctx.envelope.key(h.worldId, "backup"), function()
		return root
	end))
end

-- Replaces a damaged root with the validated backup. Call only after the player confirms.
-- Finds a usable fallback: the rolling backup, then the pre-migration copy.
function lock.findBackup(ctx: Ctx, worldId: string, owner: number): (any, any, any)
	local why: any = "No backup"
	for _, suffix in { "backup", "premig" } do
		local payload, root, w = lock.inspect(ctx, ctx.envelope.key(worldId, suffix), worldId, owner)
		if payload then
			return payload, root, nil
		elseif root == "readfail" then
			return nil, nil, w
		end
		why = w
	end
	return nil, nil, why
end

-- Makes sure a world has at least one backup.
function lock.ensureBackup(ctx: Ctx, h: Handle): boolean
	local ok, cur = ctx.store.get(W, ctx.envelope.key(h.worldId, "backup"))
	if not ok then
		return false
	end
	return cur ~= nil or lock.backup(ctx, h)
end

function lock.restore(ctx: Ctx, worldId: string, owner: number): (boolean, string?)
	local payload, root, why = lock.findBackup(ctx, worldId, owner)
	if not payload then
		return false, why
	end
	local refused = false
	local done = ctx.store.update(W, ctx.envelope.key(worldId), function(old)
		refused = type(old) == "table"
			and (
				busy(old, ctx.now())
				or (old.owner ~= nil and old.owner ~= owner)
				or (num(old.schema) or 0) > ctx.schema.VERSION
			)
		if refused then
			return nil
		end
		local prev = if type(old) == "table" and type(old.generation) == "number" then old.generation else 0
		local fresh = ctx.envelope.pack(worldId, owner, math.max(prev, root.generation) + 1, payload, nil)
		fresh.sessions = (num(root.sessions) or 1) + 1000
		return fresh
	end)
	if not done or refused then
		return false, "Could not restore the backup"
	end
	return true, nil
end

function lock.delete(ctx: Ctx, worldId: string): boolean
	local key = ctx.envelope.key(worldId)
	local ok, root = ctx.store.get(W, key)
	if not ok or (type(root) == "table" and busy(root, ctx.now())) then
		return false
	end
	local a = ctx.store.remove(W, key)
	ctx.store.remove(W, ctx.envelope.key(worldId, "backup"))
	ctx.store.remove(W, ctx.envelope.key(worldId, "premig"))
	return a
end

return lock
