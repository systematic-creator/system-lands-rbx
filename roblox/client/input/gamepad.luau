--!strict
-- Controller and developer keyboard input (B013).

local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local bindings = require(script.Parent.bindings)
local router = require(script.Parent.router)
local holdtap = require(script.Parent.holdtap)

-- Buttons with a tap and a hold action only act on tap or hold outside menus (D63).
local holds: { [string]: holdtap.Tracker } = {}
local holdMenu: { [string]: boolean } = {}
for key, h in bindings.hold do
	holds[key] = holdtap.new(h.seconds)
end

export type Pad = {
	left: Vector2,
	right: Vector2,
	zoom: number,
	using: boolean,
	keys: { [string]: boolean },
	releaseAll: () -> (),
}

local gamepad = {}

local function dead(v: Vector3): Vector2
	local s = Vector2.new(v.X, v.Y)
	return if s.Magnitude < 0.15 then Vector2.zero else s
end

function gamepad.start(r: router.Router): Pad
	-- The View button switches cameras here, so it must not start Roblox UI selection.
	GuiService.AutoSelectGuiEnabled = false
	local pad: Pad = {
		left = Vector2.zero,
		right = Vector2.zero,
		zoom = 0,
		using = UserInputService.GamepadEnabled and not UserInputService.TouchEnabled,
		keys = {},
		releaseAll = function() end,
	}
	local triggers: { [string]: number } = {}
	local active: any = nil

	-- Lets go of everything held, for example when a controller disconnects.
	pad.releaseAll = function()
		table.clear(pad.keys)
		table.clear(triggers)
		table.clear(holdMenu)
		for _, t in holds do
			holdtap.cancel(t)
		end
		pad.left, pad.right, pad.zoom = Vector2.zero, Vector2.zero, 0
		router.fire(r, "releaseAll")
	end
	UserInputService.GamepadDisconnected:Connect(function(which)
		if active == nil or active == which then
			active = nil
			pad.releaseAll()
			if UserInputService.TouchEnabled or UserInputService.KeyboardEnabled then
				pad.using = false
			end
		end
	end)
	UserInputService.GamepadConnected:Connect(function(which)
		active = active or which
		if not UserInputService.TouchEnabled then
			pad.using = true
		end
	end)
	UserInputService.WindowFocusReleased:Connect(pad.releaseAll)
	GuiService.MenuOpened:Connect(pad.releaseAll)

	UserInputService.InputBegan:Connect(function(input, processed)
		local key = input.KeyCode.Name
		if bindings.isPad(input.UserInputType.Name) then
			active = input.UserInputType
			pad.using = true
			pad.keys[key] = true
			local mode = r.mode()
			if
				mode == "top"
				and pad.keys.ButtonL1
				and pad.keys.ButtonR1
				and (key == "ButtonL1" or key == "ButtonR1")
			then
				router.fire(r, "all")
				return
			end
			local h = bindings.hold[key]
			if h then
				if mode == "menu" then
					-- In a menu the button keeps its plain action, such as moving the selection up.
					holdMenu[key] = true
					local action = bindings.action(mode, key)
					if action then
						router.fire(r, action)
					end
				else
					holdMenu[key] = false
					local tracker = holds[key]
					holdtap.press(tracker, os.clock())
					task.delay(h.seconds, function()
						if holdtap.update(tracker, os.clock()) then
							router.fire(r, h.hold)
						end
					end)
				end
				return
			end
			local action = bindings.action(mode, key)
			if action then
				router.fire(r, action)
			end
		elseif
			input.UserInputType == Enum.UserInputType.Keyboard
			and not processed
			and not UserInputService:GetFocusedTextBox()
		then
			pad.keys[key] = true
			local action = bindings.keyAction(r.mode(), key)
			if action then
				router.fire(r, action)
			end
		elseif input.UserInputType == Enum.UserInputType.Touch and pad.using then
			pad.using = false
			pad.releaseAll()
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if not bindings.isPad(input.UserInputType.Name) then
			return
		end
		if active ~= nil and active ~= input.UserInputType then
			if input.Position.Magnitude < 0.5 then
				return
			end
			active = input.UserInputType
		end
		if not pad.using and input.Position.Magnitude > 0.5 then
			pad.using = true
		end
		if input.KeyCode == Enum.KeyCode.Thumbstick1 then
			pad.left = dead(input.Position)
		elseif input.KeyCode == Enum.KeyCode.Thumbstick2 then
			pad.right = dead(input.Position)
		elseif input.KeyCode == Enum.KeyCode.ButtonL2 or input.KeyCode == Enum.KeyCode.ButtonR2 then
			triggers[input.KeyCode.Name] = input.Position.Z
			pad.zoom = (triggers.ButtonL2 or 0) - (triggers.ButtonR2 or 0)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		local key = input.KeyCode.Name
		local was = pad.keys[key]
		pad.keys[key] = nil
		if not was then
			return
		end
		local h = bindings.hold[key]
		local isPad = bindings.isPad(input.UserInputType.Name)
		if h and isPad then
			if holdMenu[key] then
				holdMenu[key] = nil
				return
			end
			local result = holdtap.release(holds[key], os.clock())
			if result == "tap" then
				router.fire(r, h.tap)
			elseif result == "hold" then
				router.fire(r, h.hold)
			end
			return
		end
		local action = if isPad then bindings.direct[key] else bindings.keyboard[key]
		local up = action and bindings.release[action]
		if up then
			router.fire(r, up)
		end
	end)
	return pad
end

-- Combined move input from the left stick or WASD.
function gamepad.move(pad: Pad): Vector2
	local k = pad.keys
	local x = (if k.D then 1 else 0) - (if k.A then 1 else 0)
	local y = (if k.W then 1 else 0) - (if k.S then 1 else 0)
	if x ~= 0 or y ~= 0 then
		return Vector2.new(x, y).Unit
	end
	return pad.left
end

return gamepad
