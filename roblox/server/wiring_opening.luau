--!strict
-- M3 scenario: new worlds start the authored opening. Older saves keep the test world.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local play = require(Shared.api.play)
local opening = require(Shared.api.opening)
local creation = require(Shared.system.creation)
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

-- B077: new authored worlds go through world settings and character creation.
function scenario.creates(): boolean
	return not scenario.sandbox
end

-- Typed names are filtered before they are saved or shown. Returns nil and a reason on failure.
local function filterName(name: string, user: number): (string?, string?)
	if creation.isPreset(name) then
		return name, nil
	end
	local ok, out = pcall(function()
		local result = game:GetService("TextService"):FilterStringAsync(name, user)
		return result:GetNonChatStringForBroadcastAsync()
	end)
	if not ok then
		return nil, "Names can't be checked right now. Pick a ready-made name."
	elseif out ~= name then
		return nil, "That name isn't allowed. Try another."
	end
	return name, nil
end

-- Validates the choices in a CreateWorld command. Returns a function that applies them.
function scenario.prepare(cmd: any, user: number): (((any) -> ())?, string?)
	local preset = creation.preset(cmd.preset)
	if not preset then
		return nil, "Unknown world preset"
	end
	local draft, why = creation.decode(cmd)
	if not draft then
		return nil, why
	end
	local name, refused = filterName(draft.name, user)
	if not name then
		return nil, refused
	end
	return function(st: any)
		creation.applyPreset(st.extra.world.base.header.settings, preset)
		creation.apply(st, draft)
	end,
		nil
end

function scenario.setup(st: any, isNew: boolean)
	if st.extra.authored then
		opening.setup(st).now = os.clock
	else
		sandbox.setup(st, isNew)
	end
end

return scenario
