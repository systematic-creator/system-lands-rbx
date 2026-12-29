--!strict
-- S3 scenario: the streamed Valewood test world (B029).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local play = require(Shared.api.play)
local overworld = require(Shared.api.overworld)
local cellhost = require(script.Parent.cellhost)

local scenario = {}

function scenario.empty(seed: number): any
	return overworld.new(play, seed)
end

function scenario.populate(st: any)
	overworld.populate(st)
end

function scenario.setup(st: any, _isNew: boolean)
	overworld.install(st)
end

scenario.newHost = cellhost.new

return scenario
