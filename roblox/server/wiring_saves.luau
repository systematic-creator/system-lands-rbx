--!strict
-- Connects slots, autosave and items to the session host (B022).
-- `scenario` provides empty(seed), populate(st) and optionally setup(st, isNew).

local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local tune = require(Shared.core.tune)
local tuning = require(Shared.data.tuning)
local serialize = require(Shared.save.serialize)
local goods = require(Shared.api.goods)
local storage = require(script.Parent.storage)
local lock = require(script.Parent.lock)
local slots = require(script.Parent.slots)
local autosave = require(script.Parent.autosave)

local wiring = {}

local HANDLED = {
	ListSlots = true,
	CreateWorld = true,
	OpenWorld = true,
	DeleteWorld = true,
	RestoreWorld = true,
	SaveNow = true,
	SaveQuit = true,
}

function wiring.new(
	index: any,
	scenario: any,
	send: ({ any }) -> (),
	setPlay: (any?) -> (),
	log: ((string, any) -> ())?
): any
	local report = log
		or function(system: string, err: any)
			warn("[System Lands] " .. system .. ": " .. tostring(err))
		end
	local rand = Random.new()
	local temporary = false
	local store = storage.datastore(DataStoreService, function()
		local o = Instance.new("DataStoreGetOptions")
		o.UseCache = false
		return o
	end)
	-- Only an unpublished Studio session falls back to memory. A live server never does.
	if RunService:IsStudio() and not store.get(storage.INDEX, "probe") then
		store = storage.memory()
		temporary = true
	end
	local ctx: lock.Ctx = {
		store = storage.retrying(store, 3, function(s)
			task.wait(s)
		end, function(msg)
			report("storage", msg)
		end),
		codec = require(Shared.save.codec),
		envelope = require(Shared.save.envelope),
		migrate = require(Shared.save.migrate),
		schema = require(Shared.schema.save),
		index = index,
		now = os.time,
		job = if game.JobId ~= "" then game.JobId else "studio",
		token = function()
			return HttpService:GenerateGUID(false)
		end,
		lease = tune.number(tuning, "lock_lease_seconds"),
	}

	local api: any = {}
	local auto: autosave.Auto? = nil
	local active: any = nil
	local activeSlot = 0
	local busy = false
	local unloadable: { [string]: boolean } = {}

	local function list(user: number, message: string?, restore: any?)
		local idx, err = slots.read(ctx, user)
		local out = {}
		if idx then
			for n = 1, slots.COUNT do
				local e = idx.slots[tostring(n)]
				table.insert(
					out,
					if e then { slot = n, id = e.world_id, name = e.name, saved = e.saved } else { slot = n }
				)
			end
		end
		send({
			{
				type = "Slots",
				ok = idx ~= nil,
				slots = out,
				last = idx and idx.last,
				message = message or err,
				restore = restore,
				temporary = temporary,
				create = if scenario.creates and scenario.creates() then true else nil,
			},
		})
	end

	local function abandon()
		auto, active = nil, nil
		local ok, err = pcall(setPlay, nil)
		if not ok then
			report("close world", err)
		end
	end

	local function begin(h: lock.Handle, n: number, st: any)
		active, activeSlot = st, n
		local a = autosave.new(
			ctx,
			h,
			function()
				return serialize.write(st)
			end,
			tune.number(tuning, "autosave_seconds"),
			tune.number(tuning, "event_save_coalesce"),
			tune.number(tuning, "backup_every")
		)
		a.onState = function(state, detail)
			if state == "retry" or state == "warning" or state == "lost" then
				report("save", detail or "save failed")
			end
			send({
				{
					type = "SaveState",
					state = state,
					bytes = if type(detail) == "number" then detail else nil,
				},
			})
		end
		auto = a
		local ok, err = pcall(function()
			local view = goods.view(st)
			send({ { type = "WorldOpened", slot = n, temporary = temporary } })
			setPlay(st)
			send({ view })
		end)
		if not ok then
			report("open world", err)
			abandon()
			lock.release(ctx, h)
			list(h.owner, "This world could not be opened. Your save was not changed.")
			return
		end
		task.spawn(lock.ensureBackup, ctx, h)
	end

	local function finish(): boolean
		local a = auto
		if not a then
			return true
		end
		local waited = 0
		while a.saving and waited < 15 do
			waited += task.wait(0.1)
		end
		if a.lost then
			abandon()
			return true
		end
		local closed, err = pcall(setPlay, nil)
		if not closed then
			report("close world", err)
		end
		local ok = autosave.close(a)
		if a.lost then
			abandon()
			return true
		end
		if not ok then
			setPlay(active)
			return false
		end
		slots.touch(ctx, a.handle, activeSlot)
		auto, active = nil, nil
		return true
	end

	local function setup(st: any, isNew: boolean)
		if scenario.setup then
			scenario.setup(st, isNew)
		end
	end

	local handlers: { [string]: (number, any) -> () } = {}
	handlers.ListSlots = function(user)
		if not auto then
			list(user)
		end
	end
	handlers.CreateWorld = function(user, cmd)
		if auto then
			return
		end
		local apply: ((any) -> ())? = nil
		if scenario.creates and scenario.creates() then
			local fn, refused = scenario.prepare(cmd, user)
			if not fn then
				send({ { type = "CommandRejected", reason = refused or "Invalid character" } })
				return
			end
			apply = fn
		end
		local seed = rand:NextInteger(1, 999999)
		local id = slots.newWorldId(function()
			return rand:NextInteger(1, 36)
		end)
		local st = scenario.empty(seed)
		scenario.populate(st)
		local w = serialize.attach(st, id, seed)
		serialize.giveStartingKit(w, st.party.members[1].id)
		if apply then
			apply(st)
		end
		setup(st, true)
		goods.install(st)
		local h, why =
			slots.create(ctx, user, cmd.slot, id, "World " .. seed, serialize.write(st), cmd.replace)
		if h then
			begin(h, cmd.slot, st)
		else
			list(user, why)
		end
	end
	local function offer(user: number, n: number): any
		local idx = slots.read(ctx, user)
		local e = idx and idx.slots[tostring(n)]
		if e and lock.findBackup(ctx, e.world_id, user) then
			return { slot = n, id = e.world_id, name = e.name }
		end
		return nil
	end

	handlers.OpenWorld = function(user, cmd)
		if auto then
			return
		end
		local h, payload, why = slots.open(ctx, user, cmd.slot)
		if not h then
			local restore = if payload == "corrupt" or payload == "missing"
				then offer(user, cmd.slot)
				else nil
			list(user, why, restore)
			return
		end
		local ok, st = pcall(function()
			local s = scenario.empty(payload.header.seed, payload)
			serialize.read(s, h.worldId, payload)
			assert(#s.party.members > 0, "save has no party")
			setup(s, false)
			goods.install(s)
			return s
		end)
		if not ok then
			report("load world", st)
			lock.release(ctx, h)
			unloadable[h.worldId] = true
			list(user, "This save could not be loaded. It was left unchanged.", offer(user, cmd.slot))
			return
		end
		unloadable[h.worldId] = nil
		begin(h, cmd.slot, st)
	end
	handlers.DeleteWorld = function(user, cmd)
		if not auto then
			local ok, why = slots.delete(ctx, user, cmd.slot, cmd.confirm)
			list(user, if ok then "World deleted" else why)
		end
	end
	handlers.RestoreWorld = function(user, cmd)
		if auto then
			return
		end
		local idx = slots.read(ctx, user)
		local e = idx and idx.slots[tostring(cmd.slot)]
		if not e or e.world_id ~= cmd.confirm then
			list(user, "That slot changed")
			return
		end
		local _, kind = lock.inspect(ctx, ctx.envelope.key(e.world_id), e.world_id, user)
		if
			kind ~= "corrupt"
			and kind ~= "missing"
			and not (type(kind) == "table" and unloadable[e.world_id])
		then
			list(user, "That save does not need restoring")
			return
		end
		local ok, why = lock.restore(ctx, e.world_id, user)
		list(user, if ok then "Backup restored" else why)
	end
	handlers.SaveNow = function(user)
		if auto then
			local a = auto
			autosave.now(a)
			if a.lost then
				abandon()
				list(user, lock.LOST)
			end
		end
	end
	handlers.SaveQuit = function(user)
		local a = auto
		if not a then
			return
		end
		if finish() then
			list(user, if a.lost then lock.LOST else "World saved")
		else
			send({ { type = "CommandRejected", reason = "Could not save. Try again in a moment." } })
		end
	end

	function api.handles(kind: string): boolean
		return HANDLED[kind] == true
	end
	function api.handle(player: Player, cmd: any)
		if busy then
			return
		end
		busy = true
		local ok, err = pcall(handlers[cmd.type] :: any, player.UserId, cmd)
		busy = false
		if not ok then
			report("save command", err)
			if auto then
				send({ { type = "CommandRejected", reason = "Something went wrong. Try again." } })
			elseif not pcall(list, player.UserId, "Something went wrong. Try again.") then
				send({
					{ type = "Slots", ok = false, slots = {}, message = "Something went wrong. Try again." },
				})
			end
		end
	end
	function api.afterCommand(kind: string)
		if active and (kind == "GiveItem" or kind == "TestGrant" or active.extra.goodsDirty) then
			active.extra.goodsDirty = nil
			send({ goods.view(active) })
		end
	end
	function api.requestSave()
		if auto then
			autosave.request(auto)
		end
	end
	-- Leaving or shutdown: retry briefly, then give up and let the lease expire.
	function api.refuse(player: Player, kind: string)
		if auto then
			send({ { type = "CommandRejected", reason = "One moment, please." } })
		elseif not busy then
			busy = true
			pcall(list, player.UserId, if kind == "ListSlots" then nil else "One moment, then try again.")
			busy = false
		end
	end

	function api.leave()
		local waited = 0
		while busy and waited < 12 do
			waited += task.wait(0.1)
		end
		busy = true
		local started = os.clock()
		for _ = 1, 3 do
			local ok, done = pcall(finish)
			if ok and done then
				break
			end
			if os.clock() - started > 10 then
				break
			end
			task.wait(1)
		end
		if auto then
			report("save", "gave up saving on leave; the last good save stays")
			pcall(lock.release, ctx, auto.handle)
		end
		if auto then
			abandon()
		end
		busy = false
	end
	task.spawn(function()
		while true do
			task.wait(1)
			local a = auto
			if a and not busy then
				local ok, err = pcall(autosave.tick, a)
				if not ok then
					report("autosave", err)
				end
				if a.lost and auto == a and not busy then
					busy = true
					abandon()
					pcall(list, a.handle.owner, lock.LOST)
					busy = false
				end
			end
		end
	end)
	return api
end

return wiring
