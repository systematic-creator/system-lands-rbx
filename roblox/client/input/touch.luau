--!strict
-- Touch input (B012): a left thumbstick, one-finger drag, two-finger pinch and taps. Also mouse for developers.

local UserInputService = game:GetService("UserInputService")

export type Handlers = {
	tap: (pos: Vector2) -> (),
	drag: (delta: Vector2) -> (),
	pinch: (scale: number) -> (),
}
export type Touch = { stick: Vector2, setStickVisible: (boolean) -> (), releaseAll: () -> () }

local touch = {}

local RADIUS = 60

function touch.start(gui: ScreenGui, h: Handlers): Touch
	local base = Instance.new("Frame")
	base.Name = "Stick"
	base.AnchorPoint = Vector2.new(0.5, 0.5)
	base.Position = UDim2.new(0, 110, 1, -100)
	base.Size = UDim2.fromOffset(RADIUS * 2, RADIUS * 2)
	base.BackgroundColor3 = Color3.new(0, 0, 0)
	base.BackgroundTransparency = 0.5
	base.Active = true
	base.Parent = gui
	local c1 = Instance.new("UICorner")
	c1.CornerRadius = UDim.new(1, 0)
	c1.Parent = base
	local knob = Instance.new("Frame")
	knob.AnchorPoint = Vector2.new(0.5, 0.5)
	knob.Position = UDim2.fromScale(0.5, 0.5)
	knob.Size = UDim2.fromOffset(56, 56)
	knob.BackgroundColor3 = Color3.fromRGB(230, 230, 230)
	knob.Parent = base
	local c2 = Instance.new("UICorner")
	c2.CornerRadius = UDim.new(1, 0)
	c2.Parent = knob

	local state: Touch
	local stickInput: InputObject? = nil
	local function setStick(pos: Vector3)
		local center = base.AbsolutePosition + base.AbsoluteSize / 2
		local d = Vector2.new(pos.X, pos.Y) - center
		if d.Magnitude > RADIUS then
			d = d.Unit * RADIUS
		end
		knob.Position = UDim2.new(0.5, d.X, 0.5, d.Y)
		state.stick = if d.Magnitude < 8 then Vector2.zero else Vector2.new(d.X, -d.Y) / RADIUS
	end
	local function release()
		stickInput = nil
		state.stick = Vector2.zero
		knob.Position = UDim2.fromScale(0.5, 0.5)
	end
	state = {
		stick = Vector2.zero,
		releaseAll = release,
		setStickVisible = function(v: boolean)
			base.Visible = v and UserInputService.TouchEnabled
			if not base.Visible then
				release()
			end
		end,
	}
	base.Visible = UserInputService.TouchEnabled

	base.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch and not stickInput then
			stickInput = input
			setStick(input.Position)
			local conn: RBXScriptConnection
			conn = input:GetPropertyChangedSignal("UserInputState"):Connect(function()
				local s = input.UserInputState
				if s == Enum.UserInputState.End or s == Enum.UserInputState.Cancel then
					conn:Disconnect()
					if stickInput == input then
						release()
					end
				end
			end)
		end
	end)

	local fingers: { [InputObject]: { start: Vector2, last: Vector2, moved: boolean } } = {}
	local mouseDrag = false
	local function v2(p: Vector3): Vector2
		return Vector2.new(p.X, p.Y)
	end

	state.releaseAll = function()
		release()
		table.clear(fingers)
		mouseDrag = false
	end
	UserInputService.WindowFocusReleased:Connect(state.releaseAll)

	UserInputService.InputBegan:Connect(function(input, processed)
		if processed or input == stickInput then
			return
		end
		if input.UserInputType == Enum.UserInputType.Touch then
			fingers[input] = { start = v2(input.Position), last = v2(input.Position), moved = false }
		elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
			h.tap(v2(input.Position))
		elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
			mouseDrag = true
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if input == stickInput then
			setStick(input.Position)
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseMovement and mouseDrag then
			h.drag(v2(input.Delta))
			return
		elseif input.UserInputType == Enum.UserInputType.MouseWheel then
			h.pinch(if input.Position.Z > 0 then 1.1 else 0.9)
			return
		end
		local f = fingers[input]
		if not f then
			return
		end
		local pos = v2(input.Position)
		local other = nil
		for i, o in fingers do
			if i ~= input then
				other = o
			end
		end
		if other then
			f.moved, other.moved = true, true
			local before = (f.last - other.last).Magnitude
			local after = (pos - other.last).Magnitude
			if before > 10 and after > 10 then
				h.pinch(after / before)
			end
		else
			if (pos - f.start).Magnitude > 12 then
				f.moved = true
			end
			if f.moved then
				h.drag(pos - f.last)
			end
		end
		f.last = pos
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input == stickInput then
			release()
		end
		if input.UserInputType == Enum.UserInputType.MouseButton2 then
			mouseDrag = false
		end
		local f = fingers[input]
		if f then
			fingers[input] = nil
			if not f.moved then
				h.tap(v2(input.Position))
			end
		end
	end)
	return state
end

return touch
