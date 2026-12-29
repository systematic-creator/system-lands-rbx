--!strict
-- Small non-blocking save indicator (B022).

local indicator = {}

function indicator.new(gui: ScreenGui): (e: any) -> ()
	local l = Instance.new("TextLabel")
	l.Name = "SaveIndicator"
	l.AnchorPoint = Vector2.new(1, 1)
	l.Position = UDim2.new(1, -8, 1, -176)
	l.Size = UDim2.fromOffset(240, 28)
	l.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
	l.BackgroundTransparency = 0.3
	l.TextColor3 = Color3.new(1, 1, 1)
	l.Font = Enum.Font.GothamMedium
	l.TextSize = 16
	l.Visible = false
	l.Parent = gui
	local n = 0
	return function(e: any)
		n += 1
		local mine = n
		if e.state == "retry" or e.state == "hide" then
			l.Visible = false
			return
		end
		l.Visible = true
		if e.state == "saving" then
			l.Text = "Saving..."
		elseif e.state == "lost" then
			l.Text = "! Opened elsewhere"
		elseif e.state == "warning" then
			l.Text = "! Save failed, retrying"
		else
			l.Text = string.format("Saved (%.1f KB)", (e.bytes or 0) / 1000)
			task.delay(3, function()
				if n == mine then
					l.Visible = false
				end
			end)
		end
	end
end

return indicator
