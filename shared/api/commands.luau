--!strict
-- Commands are the only inputs to the session (B006). Payloads are plain data.
-- S0 defines the commands the foundation needs; gameplay commands arrive with their milestones.

export type Command = {
	type: string,
	[string]: any,
}

export type FieldSpec = {
	kind: "number" | "string" | "boolean",
	optional: boolean?,
	integer: boolean?,
	min: number?,
	max: number?,
}

local commands = {}

-- Command type -> field specs.
commands.SPECS = {
	-- Asks for the build label and tag counts.
	RequestBuildInfo = {},
	-- Advances simulation time by a number of fixed steps (used by the host and tests).
	AdvanceSteps = {
		steps = { kind = "number", integer = true, min = 1, max = 100 },
	},
	-- S1: time, control and orders (B008, B009).
	SetSpeed = { speed = { kind = "number", integer = true, min = 0, max = 10 } },
	TogglePause = {},
	SetControl = { member = { kind = "string", optional = true } },
	Steer = {
		dx = { kind = "number", min = -1, max = 1 },
		dz = { kind = "number", min = -1, max = 1 },
		sprint = { kind = "boolean", optional = true },
	},
	IssueOrder = {
		member = { kind = "string" },
		kind = { kind = "string" },
		x = { kind = "number", min = -10000, max = 10000, optional = true },
		z = { kind = "number", min = -10000, max = 10000, optional = true },
		target = { kind = "string", optional = true },
		append = { kind = "boolean", optional = true },
	},
	UndoOrder = { member = { kind = "string" } },
	ClearOrders = { member = { kind = "string" } },
	SetOnScreen = { member = { kind = "string" }, visible = { kind = "boolean" } },
	-- S2: saves and items (B022).
	ListSlots = {},
	CreateWorld = {
		slot = { kind = "number", integer = true, min = 1, max = 3 },
		replace = { kind = "string", optional = true },
	},
	OpenWorld = { slot = { kind = "number", integer = true, min = 1, max = 3 } },
	DeleteWorld = {
		slot = { kind = "number", integer = true, min = 1, max = 3 },
		confirm = { kind = "string" },
	},
	RestoreWorld = {
		slot = { kind = "number", integer = true, min = 1, max = 3 },
		confirm = { kind = "string" },
	},
	SaveNow = {},
	SaveQuit = {},
	GiveItem = {
		from = { kind = "string" },
		to = { kind = "string" },
		index = { kind = "number", integer = true, min = 1, max = 500 },
		qty = { kind = "number", integer = true, min = 1, max = 50 },
	},
	TestGrant = {},
	-- S3: world interaction (B029).
	Interact = {},
	-- S4: combat (B037).
	Attack = { heavy = { kind = "boolean", optional = true } },
	Dodge = { dx = { kind = "number", min = -1, max = 1 }, dz = { kind = "number", min = -1, max = 1 } },
	Block = { on = { kind = "boolean" } },
	SetStance = { member = { kind = "string" }, stance = { kind = "string" } },
	TestFight = { kind = { kind = "string" } },
} :: { [string]: { [string]: FieldSpec } }

local function isPlain(value: any, depth: number): boolean
	local t = type(value)
	if t == "nil" or t == "boolean" or t == "string" then
		return true
	end
	if t == "number" then
		return value == value and value ~= math.huge and value ~= -math.huge
	end
	if t ~= "table" or depth > 6 then
		return false
	end
	for k, v in value :: { [any]: any } do
		local kt = type(k)
		if kt ~= "string" and kt ~= "number" then
			return false
		end
		if not isPlain(v, depth + 1) then
			return false
		end
	end
	return true
end

-- Returns true, or false plus a reason. Checks type, known command, fields, ranges and plain data.
function commands.validate(command: any): (boolean, string?)
	if type(command) ~= "table" then
		return false, "command must be a table"
	end
	if type(command.type) ~= "string" then
		return false, "command type must be a string"
	end
	local spec = commands.SPECS[command.type]
	if spec == nil then
		return false, "unknown command: " .. command.type
	end
	if not isPlain(command, 0) then
		return false, "command payload must be plain data"
	end
	for key in command :: { [any]: any } do
		if key ~= "type" and spec[key] == nil then
			return false, "unexpected field " .. tostring(key) .. " on " .. command.type
		end
	end
	for field, rule in spec do
		local value = command[field]
		if value == nil then
			if not rule.optional then
				return false, "missing field " .. field .. " on " .. command.type
			end
			continue
		end
		if type(value) ~= rule.kind then
			return false, "field " .. field .. " must be a " .. rule.kind
		end
		if rule.kind == "number" then
			local n = value :: number
			if rule.integer and n % 1 ~= 0 then
				return false, "field " .. field .. " must be an integer"
			end
			if rule.min ~= nil and n < rule.min then
				return false, "field " .. field .. " is below " .. tostring(rule.min)
			end
			if rule.max ~= nil and n > rule.max then
				return false, "field " .. field .. " is above " .. tostring(rule.max)
			end
		end
	end
	return true, nil
end

return commands
