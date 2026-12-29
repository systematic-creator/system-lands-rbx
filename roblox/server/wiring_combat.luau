--!strict
-- S4 scenario: combat and AI on the streamed test world (B037).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local overworld = require(Shared.api.overworld)
local combat = require(Shared.api.combat)
local sheets = require(Shared.api.sheets)
local stealth = require(Shared.api.stealth)
local autonomy = require(Shared.api.autonomy)
local worldScenario = require(script.Parent.wiring_world)

local scenario = {}
scenario.empty = worldScenario.empty
scenario.populate = worldScenario.populate
scenario.newHost = worldScenario.newHost

function scenario.setup(st: any, isNew: boolean)
	worldScenario.setup(st, isNew)
	-- Until camps exist, the starting point is the shelter.
	combat.install(st, overworld.start())
	sheets.install(st, overworld.start())
	stealth.install(st).now = os.clock
	autonomy.install(st)
end

return scenario
