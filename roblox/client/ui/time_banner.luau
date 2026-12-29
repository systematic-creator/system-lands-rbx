--!strict
-- Compact clock and speed banner (B015, spec 3.2).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local clock = require(ReplicatedStorage:WaitForChild("Shared").sim.time)

local banner = {}

function banner.new(gui: ScreenGui): (elapsed: number, speed: number) -> ()
	local label = Instance.new("TextLabel")
	label.Name = "TimeBanner"
	label.AnchorPoint = Vector2.new(0.5, 0)
	label.Position = UDim2.new(0.5, 0, 0, 4)
	label.Size = UDim2.new(0.36, 0, 0, 44)
	label.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
	label.BackgroundTransparency = 0.2
	label.TextColor3 = Color3.new(1, 1, 1)
	label.Font = Enum.Font.GothamBold
	label.TextScaled = true
	label.Text = ""
	label.Visible = false
	label.Parent = gui
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = 26
	limit.Parent = label
	return function(elapsed: number, speed: number)
		label.Visible = true
		local cal = clock.calendar(elapsed)
		local state = if speed == 0 then "|| PAUSED" else string.format("> %dx", speed)
		label.Text = string.format("%s  %02d:%02d  %s", clock.label(elapsed), cal.hour, cal.minute, state)
		label.BackgroundColor3 = if speed == 0 then Color3.fromRGB(120, 70, 0) else Color3.fromRGB(15, 15, 15)
	end
end

return banner
