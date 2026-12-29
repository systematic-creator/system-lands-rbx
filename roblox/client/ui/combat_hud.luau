--!strict
-- Combat HUD (B037): attack, dodge and block buttons, a combat banner and edge indicators.

local router = require(script.Parent.Parent.input.router)

local hud = {}

local function button(parent: Instance, text: string, i: number): TextButton
	local b = Instance.new("TextButton")
	b.AnchorPoint = Vector2.new(1, 1)
	b.Position = UDim2.new(1, -8 - (i - 1) * 104, 1, -176)
	b.Size = UDim2.fromOffset(96, 48)
	b.BackgroundColor3 = Color3.fromRGB(110, 40, 36)
	b.BackgroundTransparency = 0.1
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 16
	b.Text = text
	b.Selectable = false
	b.Parent = parent
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 8)
	c.Parent = b
	return b
end

local function label(parent: Instance, w: number, h: number): TextLabel
	local l = Instance.new("TextLabel")
	l.AnchorPoint = Vector2.new(0.5, 0.5)
	l.Size = UDim2.fromOffset(w, h)
	l.BackgroundColor3 = Color3.fromRGB(90, 20, 20)
	l.BackgroundTransparency = 0.25
	l.TextColor3 = Color3.new(1, 1, 1)
	l.Font = Enum.Font.GothamBold
	l.TextSize = 15
	l.Text = ""
	l.Visible = false
	l.Parent = parent
	return l
end

local function pressed(input: InputObject): boolean
	return input.UserInputType == Enum.UserInputType.Touch
		or input.UserInputType == Enum.UserInputType.MouseButton1
end

function hud.new(root: Frame, r: router.Router): any
	local frame = Instance.new("Frame")
	frame.Name = "CombatButtons"
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.fromScale(1, 1)
	frame.Visible = false
	frame.Parent = root
	local attack = button(frame, "Attack", 1)
	local dodge = button(frame, "Dodge", 2)
	local block = button(frame, "Block", 3)
	local function hold(b: TextButton, down: string, up: string)
		local held: any = nil
		b.InputBegan:Connect(function(input)
			if pressed(input) and not held then
				held = input
				router.fire(r, down)
			end
		end)
		game:GetService("UserInputService").InputEnded:Connect(function(input)
			if
				held
				and (
					input == held
					or (
						input.UserInputType == Enum.UserInputType.MouseButton1
						and held.UserInputType == input.UserInputType
					)
				)
			then
				held = nil
				router.fire(r, up)
			end
		end)
	end
	hold(attack, "attackDown", "attackUp")
	hold(block, "blockDown", "blockUp")
	dodge.Activated:Connect(function()
		router.fire(r, "dodge")
	end)

	local banner = label(root, 220, 24)
	banner.Position = UDim2.new(0.5, 0, 0, 184)
	local edges = {}
	for i = 1, 4 do
		edges[i] = label(root, 44, 28)
	end
	local api = {}
	function api.update(snap: any, view: string, usingPad: boolean)
		local cb = snap.combat
		local near = false
		local me
		if cb then
			for _, m in cb.party do
				if m.id == snap.controlled then
					me = m
				end
			end
			for _, f in cb.foes do
				near = near or (f.hostile and f.state == "up" and not f.far)
			end
		end
		frame.Visible = cb ~= nil and not usingPad and view ~= "top" and (cb.active or near)
		banner.Visible = cb ~= nil and (cb.active or cb.full + cb.reduced > 12)
		if cb then
			banner.Text = if cb.active
				then string.format("In combat: %d left", cb.engaged)
				else string.format("Rigs %d + %d", cb.full, cb.reduced)
		end
		if me then
			dodge.Text = if me.dodge then "Dodge" else "Dodge..."
			block.Text = if me.block then "Blocking" else "Block"
		end
	end
	-- Marks engaged foes that are off screen.
	function api.edges(snap: any)
		local n = 0
		local cam = workspace.CurrentCamera
		if snap and snap.combat and snap.combat.active then
			for _, f in snap.combat.foes do
				if n < 4 and f.state == "up" and (f.notice == "Alerted" or f.notice == "Searching") then
					local world = Vector3.new(f.x * 4, 2, f.z * 4)
					local _, on = cam:WorldToViewportPoint(world)
					if not on then
						n += 1
						local rel = cam.CFrame:PointToObjectSpace(world)
						local d = Vector2.new(rel.X, -rel.Y)
						d = if d.Magnitude > 0.01 then d.Unit else Vector2.new(0, 1)
						edges[n].Position = UDim2.fromScale(0.5 + d.X * 0.42, 0.5 + d.Y * 0.38)
						edges[n].Text = if f.act then "!!" else "!"
						edges[n].Visible = true
					end
				end
			end
		end
		for i = n + 1, 4 do
			edges[i].Visible = false
		end
	end
	return api
end

return hud
