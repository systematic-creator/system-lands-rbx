--!strict
-- Baseline performance readout for S0: FPS, frame time, p95 frame time, frames over 100 ms, client memory.
-- Read-only. Testers record the numbers shown after each 3-minute run (spec 5.4).

local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")

local GuiService = game:GetService("GuiService")
local budget = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared").core.budget)

local overlay = {}

local WINDOW_SECONDS = 5

function overlay.start(parent: ScreenGui)
	local label = Instance.new("TextLabel")
	label.Name = "PerfReadout"
	label.AnchorPoint = Vector2.new(1, 0)
	label.Position = UDim2.new(1, -12, 0, 12)
	label.Size = UDim2.fromOffset(300, 132)
	label.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
	label.BackgroundTransparency = 0.25
	label.TextColor3 = Color3.fromRGB(235, 235, 235)
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextYAlignment = Enum.TextYAlignment.Top
	label.Font = Enum.Font.Code
	label.TextSize = 16
	label.Text = "Measuring..."
	label.Parent = parent

	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 8)
	pad.PaddingTop = UDim.new(0, 6)
	pad.Parent = label

	local device = if GuiService:IsTenFootInterface() then "console" else "phone"
	local samples: { number } = {}
	local windowTime = 0
	local sessionTime = 0
	local sessionFrames = 0
	local longFrames = 0
	local worst = 0

	RunService.RenderStepped:Connect(function(dt: number)
		table.insert(samples, dt)
		windowTime += dt
		sessionTime += dt
		sessionFrames += 1
		if dt > 0.1 then
			longFrames += 1
		end
		if dt > worst then
			worst = dt
		end
		if windowTime < WINDOW_SECONDS then
			return
		end

		local sorted = samples
		table.sort(sorted)
		local p95 = sorted[math.max(1, math.ceil(#sorted * 0.95))]
		local fps = #samples / windowTime
		local memory = Stats:GetTotalMemoryUsageMb()
		local state, cap = budget.memory(device, memory)

		label.Text = table.concat({
			string.format("FPS (5 s): %.1f", fps),
			string.format("p95 frame: %.2f ms", p95 * 1000),
			string.format("Worst frame: %.1f ms", worst * 1000),
			string.format("Frames > 100 ms: %d", longFrames),
			string.format(
				"Memory: %.0f/%d MB%s",
				memory,
				cap,
				if state == "ok" then "" else " (" .. state .. ")"
			),
			string.format(
				"Session: %.0f s, avg %.1f FPS",
				sessionTime,
				sessionFrames / math.max(sessionTime, 1e-6)
			),
		}, "\n")

		table.clear(samples)
		windowTime = 0
	end)
end

return overlay
