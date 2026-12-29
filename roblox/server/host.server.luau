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
local gridReference = require(script.Parent.grid_reference)

local commandRemote, eventRemote = remotes.create()

local current = session.new({ registry = registry, tuning = tuning }, {
	seed = 1,
	buildLabel = buildLabel.stage,
})

gridReference.build(workspace)

-- Per-player command rate limit: at most `remote_commands_per_second` in any one-second window.
local limit: number = tune.number(tuning, "remote_commands_per_second")
local windows: { [Player]: { start: number, count: number } } = {}

local function allow(player: Player): boolean
	local now = os.clock()
	local window = windows[player]
	if window == nil or now - window.start >= 1 then
		windows[player] = { start = now, count = 1 }
		return true
	end
	if window.count >= limit then
		return false
	end
	window.count += 1
	return true
end

local function sendBuildInfo(player: Player)
	eventRemote:FireClient(player, { session.buildInfo(current) })
end

commandRemote.OnServerEvent:Connect(function(player: Player, command: any)
	if not allow(player) then
		return
	end
	local ok = commands.validate(command)
	if not ok then
		return
	end
	-- Clients may only ask for build info in S0. Stepping is driven by the server.
	if command.type == "RequestBuildInfo" then
		sendBuildInfo(player)
	end
end)

Players.PlayerAdded:Connect(sendBuildInfo)
for _, player in Players:GetPlayers() do
	sendBuildInfo(player)
end

Players.PlayerRemoving:Connect(function(player: Player)
	windows[player] = nil
end)

RunService.Heartbeat:Connect(function(dt: number)
	session.advance(current, dt)
end)

local info = session.buildInfo(current)
print(string.format("[System Lands] server ready: %s", tostring(info.label)))
