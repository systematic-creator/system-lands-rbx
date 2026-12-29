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
		-- B077: world preset and character, encoded by system/creation.
		preset = { kind = "string", optional = true },
		name = { kind = "string", optional = true },
		look = { kind = "string", optional = true },
		stats = { kind = "string", optional = true },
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
	SetSneak = { member = { kind = "string" }, on = { kind = "boolean" } },
	-- M3: stealth actions and ambush planning.
	StealthAct = {
		kind = { kind = "string" },
		member = { kind = "string", optional = true },
		target = { kind = "string", optional = true },
		x = { kind = "number", min = -10000, max = 10000, optional = true },
		z = { kind = "number", min = -10000, max = 10000, optional = true },
	},
	Ambush = {
		op = { kind = "string" },
		member = { kind = "string", optional = true },
		target = { kind = "string", optional = true },
		kind = { kind = "string", optional = true },
	},
	Behavior = {
		member = { kind = "string" },
		op = { kind = "string" },
		value = { kind = "string", optional = true },
		slot = { kind = "number", integer = true, min = 1, max = 6, optional = true },
	},
	Guide = { op = { kind = "string" } },
	Quest = { op = { kind = "string" }, id = { kind = "string" } },
	RequestSheet = { kind = { kind = "string" }, id = { kind = "string", optional = true } },
	Talk = { id = { kind = "string" }, choice = { kind = "number", integer = true, min = 0, max = 8 } },
	Trade = {
		side = { kind = "string" },
		index = { kind = "number", integer = true, min = 1, max = 500 },
		qty = { kind = "number", integer = true, min = 1, max = 50 },
	},
} :: { [string]: { [string]: FieldSpec } }

commands.MAX_STRING = 64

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
		return false, "unknown command: " .. string.sub(command.type, 1, 40)
	end
	for key in command :: { [any]: any } do
		if key ~= "type" and spec[key] == nil then
			return false, "unexpected field " .. string.sub(tostring(key), 1, 40) .. " on " .. command.type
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
		if rule.kind == "string" and #(value :: string) > commands.MAX_STRING then
			return false, "field " .. field .. " is too long"
		end
		if rule.kind == "number" then
			local n = value :: number
			if rule.integer and n % 1 ~= 0 then
				return false, "field " .. field .. " must be an integer"
			end
			if n ~= n or n == math.huge or n == -math.huge then
				return false, "command payload must be plain data"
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
