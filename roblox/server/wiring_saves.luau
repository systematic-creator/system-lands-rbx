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

function wiring.new(index: any, scenario: any, send: ({ any }) -> (), setPlay: (any?) -> ()): any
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
		store = store,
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
			},
		})
	end

	local function begin(h: lock.Handle, n: number, st: any)
		goods.install(st)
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
			send({
				{
					type = "SaveState",
					state = state,
					bytes = if type(detail) == "number" then detail else nil,
				},
			})
		end
		auto = a
		send({ { type = "WorldOpened", slot = n, temporary = temporary } })
		setPlay(st)
		send({ goods.view(st) })
	end

	local function finish(): boolean
		local a = auto
		if not a then
			return true
		end
		while a.saving do
			task.wait(0.1)
		end
		setPlay(nil)
		local ok = autosave.close(a)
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
		local seed = rand:NextInteger(1, 999999)
		local id = slots.newWorldId(function()
			return rand:NextInteger(1, 36)
		end)
		local st = scenario.empty(seed)
		scenario.populate(st)
		local w = serialize.attach(st, id, seed)
		serialize.giveStartingKit(w, st.party.members[1].id)
		setup(st, true)
		local h, why =
			slots.create(ctx, user, cmd.slot, id, "World " .. seed, serialize.write(st), cmd.replace)
		if h then
			begin(h, cmd.slot, st)
		else
			list(user, why)
		end
	end
	handlers.OpenWorld = function(user, cmd)
		if auto then
			return
		end
		local h, payload, why = slots.open(ctx, user, cmd.slot)
		if not h then
			local restore = nil
			if payload == "corrupt" then
				local idx = slots.read(ctx, user)
				local e = idx and idx.slots[tostring(cmd.slot)]
				if e and lock.inspect(ctx, ctx.envelope.key(e.world_id, "backup"), e.world_id, user) then
					restore = { slot = cmd.slot, id = e.world_id, name = e.name }
				end
			end
			list(user, why, restore)
			return
		end
		local st = scenario.empty(payload.header.seed)
		serialize.read(st, h.worldId, payload)
		setup(st, false)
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
		if kind ~= "corrupt" then
			list(user, "That save does not need restoring")
			return
		end
		local ok, why = lock.restore(ctx, e.world_id, user)
		list(user, if ok then "Backup restored" else why)
	end
	handlers.SaveNow = function()
		if auto then
			autosave.now(auto)
		end
	end
	handlers.SaveQuit = function(user)
		if auto and finish() then
			list(user, "World saved")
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
			warn("[System Lands] save command failed: " .. tostring(err))
			send({ { type = "CommandRejected", reason = "Something went wrong. Try again." } })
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
	function api.leave()
		while busy do
			task.wait(0.1)
		end
		busy = true
		for _ = 1, 3 do
			if finish() then
				break
			end
			task.wait(2)
		end
		if auto then
			auto, active = nil, nil
			setPlay(nil)
		end
		busy = false
	end
	task.spawn(function()
		while true do
			task.wait(1)
			if auto and not busy then
				autosave.tick(auto)
			end
		end
	end)
	return api
end

return wiring
