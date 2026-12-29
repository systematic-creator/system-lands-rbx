--!strict
-- Dev console overlay: shows caught errors from the client and the server.
-- Hidden until something goes wrong or the tester opens it.

local devConsole = {}

function devConsole.new(gui: ScreenGui, big: boolean): any
	local scale = if big then 1.5 else 1
	local badge = Instance.new("TextButton")
	badge.Name = "DevBadge"
	badge.AnchorPoint = Vector2.new(0.5, 1)
	badge.Position = UDim2.new(0.5, 0, 1, -8 * scale)
	badge.Size = UDim2.fromOffset(150 * scale, 44 * scale)
	badge.BackgroundColor3 = Color3.fromRGB(130, 40, 30)
	badge.TextColor3 = Color3.new(1, 1, 1)
	badge.Font = Enum.Font.GothamBold
	badge.TextSize = 16 * scale
	badge.Selectable = false
	badge.Visible = false
	badge.ZIndex = 40
	badge.Parent = gui

	local box = Instance.new("TextButton")
	box.Name = "DevConsole"
	box.AnchorPoint = Vector2.new(0.5, 0.5)
	box.Position = UDim2.fromScale(0.5, 0.5)
	box.Size = UDim2.fromScale(0.8, 0.7)
	box.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
	box.BackgroundTransparency = 0.05
	box.TextColor3 = Color3.fromRGB(255, 210, 190)
	box.Font = Enum.Font.Code
	box.TextSize = 14 * scale
	box.TextWrapped = true
	box.TextXAlignment = Enum.TextXAlignment.Left
	box.TextYAlignment = Enum.TextYAlignment.Top
	box.AutoButtonColor = false
	box.ClipsDescendants = true
	box.Selectable = false
	box.Visible = false
	box.ZIndex = 41
	box.Parent = gui

	local client: { string } = {}
	local server: { string } = {}
	local total, serverTotal = 0, 0
	local api: any = {}
	local function paint()
		local n = total + serverTotal
		badge.Text = string.format("Errors: %d", n)
		badge.Visible = n > 0 and not box.Visible
		if box.Visible then
			local lines = { "Dev console (tap or B to close)", "", "Client:" }
			table.insert(lines, if #client > 0 then table.concat(client, "\n") else "no errors")
			table.insert(lines, "")
			table.insert(lines, "Server:")
			table.insert(lines, if #server > 0 then table.concat(server, "\n") else "no errors")
			box.Text = table.concat(lines, "\n")
		end
	end
	function api.isOpen(): boolean
		return box.Visible
	end
	function api.toggle()
		box.Visible = not box.Visible
		paint()
	end
	function api.setClient(lines: { string }, n: number)
		client, total = lines, n
		paint()
	end
	function api.setServer(lines: { string }, n: number)
		server, serverTotal = lines, n
		paint()
	end
	badge.Activated:Connect(api.toggle)
	box.Activated:Connect(api.toggle)
	return api
end

return devConsole
