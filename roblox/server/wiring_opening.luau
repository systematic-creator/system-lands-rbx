--!strict
-- M3 scenario: new worlds start the authored opening. Older saves keep the test world.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local play = require(Shared.api.play)
local opening = require(Shared.api.opening)
local sandbox = require(script.Parent.wiring_combat)

local scenario: any = {}
scenario.newHost = sandbox.newHost

function scenario.empty(seed: number, payload: any?): any
	if scenario.sandbox or (payload and not opening.is(payload)) then
		return sandbox.empty(seed)
	end
	return opening.new(play, seed)
end

function scenario.populate(st: any)
	if st.extra.authored then
		opening.populate(st)
	else
		sandbox.populate(st)
	end
end

function scenario.setup(st: any, isNew: boolean)
	if st.extra.authored then
		opening.setup(st).now = os.clock
	else
		sandbox.setup(st, isNew)
	end
end

return scenario
