--!strict
-- Remote names and creation (B007). The server creates them; the client waits for them.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local remotes = {}

remotes.FOLDER_NAME = "SystemLandsRemotes"
remotes.COMMAND = "Command" -- RemoteEvent: client -> server, one command table
remotes.EVENT = "Event" -- RemoteEvent: server -> client, a list of event tables

local function folder(): Folder
	local existing = ReplicatedStorage:FindFirstChild(remotes.FOLDER_NAME)
	if existing and existing:IsA("Folder") then
		return existing
	end
	local created = Instance.new("Folder")
	created.Name = remotes.FOLDER_NAME
	created.Parent = ReplicatedStorage
	return created
end

-- Server only.
function remotes.create(): (RemoteEvent, RemoteEvent)
	local parent = folder()
	local function event(name: string): RemoteEvent
		local existing = parent:FindFirstChild(name)
		if existing and existing:IsA("RemoteEvent") then
			return existing
		end
		local created = Instance.new("RemoteEvent")
		created.Name = name
		created.Parent = parent
		return created
	end
	return event(remotes.COMMAND), event(remotes.EVENT)
end

-- Client only.
function remotes.waitFor(): (RemoteEvent, RemoteEvent)
	local parent = ReplicatedStorage:WaitForChild(remotes.FOLDER_NAME)
	local command = parent:WaitForChild(remotes.COMMAND) :: RemoteEvent
	local event = parent:WaitForChild(remotes.EVENT) :: RemoteEvent
	return command, event
end

return remotes
