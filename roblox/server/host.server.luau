--!strict
-- Session host (B007). Owns one session, creates remotes, answers build-info requests,
-- and steps the session at the fixed 10 Hz rate.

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
local remotes = require(RobloxShared.remotes)
local buildLabel = require(script.Parent.build_label)
local play = require(Shared.api.play)
local scenario = require(script.Parent.wiring_combat)
local authority = require(script.Parent.authority)
local replicate = require(script.Parent.replicate)
local rigsync = require(script.Parent.rigsync)
local wiringSaves = require(script.Parent.wiring_saves)

local commandRemote, eventRemote = remotes.create()

local current = session.new({ registry = registry, tuning = tuning }, {
	seed = 1,
	buildLabel = buildLabel.stage,
})

local cells = scenario.newHost()
local st: any = nil
local sync = rigsync.new()

-- One human plays each world (spec 3.1): the first player to join controls the session.
local owner: Player? = nil

local function send(list: { any })
	if owner and #list > 0 then
		eventRemote:FireClient(owner, list)
	end
end

-- Per-player command rate limit: at most `remote_commands_per_second` in any one-second window.
local gate = authority.new(tune.number(tuning, "remote_commands_per_second"))
local cache = replicate.new()

local function snapshot(): any
	return replicate.filter(cache, play.snapshot(st))
end

local saves = wiringSaves.new(current.tagIndex, scenario, send, function(nextPlay: any?)
	st = nextPlay
	current.play = nextPlay
	if st then
		cells.open(st)
		sync.frozen = false
		cache = replicate.new()
		rigsync.update(sync, st)
		send({ snapshot() })
	else
		rigsync.clear(sync)
		cells.clear()
	end
end)

local function sendBuildInfo(player: Player)
	eventRemote:FireClient(player, { session.buildInfo(current) })
end

commandRemote.OnServerEvent:Connect(function(player: Player, command: any)
	if not authority.allow(gate, player, os.clock()) then
		return
	end
	local ok = commands.validate(command)
	if not ok then
		return
	end
	if command.type == "RequestBuildInfo" then
		sendBuildInfo(player)
		if player == owner and st then
			send({ snapshot() })
		elseif player == owner then
			saves.handle(player, { type = "ListSlots" })
		end
	elseif player == owner and saves.handles(command.type) then
		saves.handle(player, command)
	elseif authority.mayPlay(player == owner, st ~= nil, command.type) then
		-- Stepping is driven by the server only.
		local out = replicate.events(session.apply(current, { command }), st.extra.combat)
		saves.afterCommand(command.type)
		cells.update()
		if command.type ~= "Steer" and command.type ~= "SetOnScreen" then
			table.insert(out, snapshot())
		end
		send(out)
	end
end)

local function joined(player: Player)
	if not owner or not st then
		owner = player
	end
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
		saves.leave()
		owner = nil
	end
end)

RunService.Heartbeat:Connect(function(dt: number)
	if not owner then
		return -- nothing advances without a player
	end
	cells.step()
	local before = current.steps
	local out = replicate.events(session.advance(current, dt), st and st.extra.combat)
	if current.steps ~= before then
		rigsync.update(sync, st)
		cells.update()
		for _, e in out do
			if e.type == "CombatEnd" then
				saves.requestSave()
				saves.afterCommand("")
			end
		end
		table.insert(out, snapshot())
	end
	send(out)
end)

game:BindToClose(function()
	saves.leave()
end)

local info = session.buildInfo(current)
print(string.format("[System Lands] server ready: %s", tostring(info.label)))
