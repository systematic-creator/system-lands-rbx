--!strict
-- Server entry point: one session, one owning player.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local RobloxShared = ReplicatedStorage:WaitForChild("RobloxShared")
local session = require(Shared.api.session)
local commands = require(Shared.api.commands)
local registry = require(Shared.data.tags)
local tuning = require(Shared.data.tuning)
local tune = require(Shared.core.tune)
local guard = require(Shared.core.guard)
local budget = require(Shared.core.budget)
local remotes = require(RobloxShared.remotes)
local buildLabel = require(script.Parent.build_label)
local play = require(Shared.api.play)
local scenario = require(script.Parent.wiring_opening)
local authority = require(script.Parent.authority)
local replicate = require(script.Parent.replicate)
local rigsync = require(script.Parent.rigsync)
local wiringSaves = require(script.Parent.wiring_saves)
local wiringLife = require(script.Parent.wiring_life)

local commandRemote, eventRemote = remotes.create()
local current = session.new({ registry = registry, tuning = tuning }, {
	seed = 1,
	buildLabel = buildLabel.stage,
})

local dev = tune.boolean(tuning, "test_build")
local g = guard.new()
g.sink = function(e)
	warn(string.format("[System Lands] %s: %s", e.system, e.message))
end
local function log(system: string, err: any)
	guard.record(g, system, err)
end

local cells = scenario.newHost(log)
local st: any = nil
local sync = rigsync.new()
local owner: Player? = nil
local leaving = false

local function send(list: { any })
	if owner and owner.Parent and #list > 0 then
		eventRemote:FireClient(owner, list)
	end
end

local gate = authority.new(tune.number(tuning, "remote_commands_per_second"))
local cooldowns: authority.Cooldowns = {}
local cache = replicate.new()
local function snapshot(): any
	return replicate.filter(cache, play.snapshot(st))
end

local saves = wiringSaves.new(current.tagIndex, scenario, send, function(nextPlay: any?)
	st = nextPlay
	current.play = nextPlay
	if st then
		guard.reset(g)
		st.guard = g
		wiringLife.install(st)
		cells.open(st)
		sync.frozen = false
		cache = replicate.new()
		rigsync.update(sync, st)
		send({ snapshot() })
	else
		rigsync.clear(sync)
		cells.clear()
	end
end, log)

local function sendBuildInfo(player: Player)
	eventRemote:FireClient(player, { session.buildInfo(current) })
end

local function runCommand(command: any)
	if command.type == "SetOnScreen" then
		local m = st.party.byId[command.member]
		local lead = st.party.controlled and st.party.byId[st.party.controlled]
		local d = if m and lead
			then math.sqrt((m.mover.x - lead.mover.x) ^ 2 + (m.mover.z - lead.mover.z) ^ 2)
			else nil
		command.visible = authority.trustedVisibility(command.visible, d)
	end
	local out = replicate.events(session.apply(current, { command }), st.extra.combat)
	guard.call(g, "goods", saves.afterCommand, command.type)
	guard.call(g, "cells", cells.update)
	if command.type ~= "Steer" and command.type ~= "SetOnScreen" then
		if st.extra.story and st.extra.goodsDirty then
			guard.call(g, "goods", saves.afterCommand, "")
		end
		table.insert(out, snapshot())
	end
	send(out)
end

commandRemote.OnServerEvent:Connect(function(player: Player, command: any)
	if not authority.allow(gate, player, os.clock()) then
		return
	end
	if not commands.validate(command) then
		return
	end
	local kind: string = command.type
	if not owner and not leaving and player.Parent then
		owner = player
	end
	if player ~= owner or leaving then
		if kind == "RequestBuildInfo" then
			sendBuildInfo(player)
			if player ~= owner then
				eventRemote:FireClient(player, {
					{
						type = "Slots",
						ok = false,
						slots = {},
						message = "Someone else is playing on this server.",
					},
				})
			end
		end
		return
	end
	if not authority.cooled(cooldowns, kind, os.clock()) then
		if saves.handles(kind) then
			guard.call(g, "saves", saves.refuse, player, kind)
		end
		return
	end
	if kind == "RequestBuildInfo" then
		sendBuildInfo(player)
		if st then
			guard.call(g, "snapshot", function()
				send({ { type = "WorldOpened" }, snapshot() })
				saves.afterCommand("GiveItem")
			end)
		else
			saves.handle(player, { type = "ListSlots" })
		end
	elseif saves.handles(kind) then
		guard.call(g, "saves", saves.handle, player, command)
	elseif authority.mayPlay(true, st ~= nil, kind) then
		guard.call(g, "command", runCommand, command)
	end
end)

local function claim(player: Player)
	owner = authority.claim(owner, player)
end

local function joined(player: Player)
	claim(player)
	rigsync.attach(sync, player)
	sendBuildInfo(player)
end

Players.PlayerAdded:Connect(joined)
for _, player in Players:GetPlayers() do
	joined(player)
end

Players.PlayerRemoving:Connect(function(player: Player)
	authority.forget(gate, player)
	if player == owner then
		leaving = true
		guard.call(g, "leave", saves.leave)
		owner = nil
		leaving = false
		table.clear(cooldowns)
		for _, other in Players:GetPlayers() do
			if other ~= player and other.Parent then
				claim(other)
				break
			end
		end
	end
end)

local function tick(dt: number)
	local before = current.steps
	local out = replicate.events(session.advance(current, dt), st.extra.combat)
	if current.steps ~= before then
		guard.frame(g, "rigs", rigsync.update, sync, st)
		guard.frame(g, "cells", cells.update)
		for _, e in out do
			if e.type == "CombatEnd" or e.type == "Checkpoint" then
				saves.requestSave()
				guard.call(g, "goods", saves.afterCommand, "")
			end
		end
		table.insert(out, snapshot())
	end
	send(out)
end

RunService.Heartbeat:Connect(function(dt: number)
	if not owner or not st then
		return -- nothing advances without a player
	end
	guard.frame(g, "cell build", cells.step)
	guard.frame(g, "simulation", tick, dt)
end)

-- Housekeeping: budget check and the dev log feed.
task.spawn(function()
	local sent, n = 0, 0
	while true do
		task.wait(2)
		n += 1
		if st and n % 5 == 0 then
			guard.call(g, "budget", function()
				local count, parts = cells.counts()
				local rigs = 0
				for _ in sync.rigs do
					rigs += 1
				end
				for _ in sync.pool.live do
					rigs += 1
				end
				for _, msg in budget.server({ cells = count, parts = parts, rigs = rigs, luaKb = gcinfo() }) do
					log("budget", msg)
				end
			end)
		end
		if dev and owner and g.version ~= sent then
			sent = g.version
			send({ { type = "DevLog", lines = guard.lines(g, 8), total = g.total } })
		end
	end
end)

game:BindToClose(function()
	leaving = true
	guard.call(g, "shutdown", saves.leave)
end)

local info = session.buildInfo(current)
print(string.format("[System Lands] server ready: %s", tostring(info.label)))
