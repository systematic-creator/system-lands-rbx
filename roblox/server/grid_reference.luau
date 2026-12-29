--!strict
-- Scale reference for the empty S0 place: a flat patch of 4-stud tiles with cell borders.
-- This is not world generation (that is S3). It only lets testers check the 4-stud tile size.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local tuning = require(Shared.data.tuning)
local tune = require(Shared.core.tune)

local grid = {}

local TILES = 32 -- one cell wide
local THICKNESS = 1

local LIGHT = Color3.fromRGB(106, 142, 78)
local DARK = Color3.fromRGB(92, 126, 68)
local BORDER = Color3.fromRGB(150, 122, 84)

function grid.build(parent: Instance)
	local studs: number = tune.number(tuning, "studs_per_tile")
	local model = Instance.new("Model")
	model.Name = "S0TileReference"

	for x = 0, TILES - 1 do
		for z = 0, TILES - 1 do
			local part = Instance.new("Part")
			part.Name = string.format("Tile_%d_%d", x, z)
			part.Anchored = true
			part.Size = Vector3.new(studs, THICKNESS, studs)
			part.Position = Vector3.new((x + 0.5) * studs, -THICKNESS / 2, (z + 0.5) * studs)
			part.Material = Enum.Material.SmoothPlastic
			part.TopSurface = Enum.SurfaceType.Smooth
			part.BottomSurface = Enum.SurfaceType.Smooth
			local edge = x == 0 or z == 0 or x == TILES - 1 or z == TILES - 1
			if edge then
				part.Color = BORDER
			else
				part.Color = if (x + z) % 2 == 0 then LIGHT else DARK
			end
			part.Parent = model
		end
	end

	-- A 4-stud marker block, one tile wide and one tile tall, beside the spawn.
	local marker = Instance.new("Part")
	marker.Name = "OneTileMarker"
	marker.Anchored = true
	marker.Size = Vector3.new(studs, studs, studs)
	marker.Position = Vector3.new(studs * 4.5, studs / 2, studs * 4.5)
	marker.Color = Color3.fromRGB(196, 170, 120)
	marker.Material = Enum.Material.SmoothPlastic
	marker.Parent = model

	local sign = Instance.new("Part")
	sign.Name = "ScaleSign"
	sign.Anchored = true
	sign.CanCollide = false
	sign.Transparency = 1
	sign.Size = Vector3.new(1, 1, 1)
	sign.Position = marker.Position + Vector3.new(0, studs, 0)
	sign.Parent = model

	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.fromOffset(260, 60)
	billboard.StudsOffset = Vector3.new(0, 2, 0)
	billboard.AlwaysOnTop = true
	billboard.Parent = sign

	local text = Instance.new("TextLabel")
	text.Size = UDim2.fromScale(1, 1)
	text.BackgroundTransparency = 0.3
	text.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
	text.TextColor3 = Color3.fromRGB(255, 255, 255)
	text.TextScaled = true
	text.Font = Enum.Font.GothamMedium
	text.Text = string.format("1 tile = %d studs\nBorder = one %d x %d cell", studs, TILES, TILES)
	text.Parent = billboard

	model.Parent = parent

	local spawn = workspace:FindFirstChildOfClass("SpawnLocation")
	if not spawn then
		local created = Instance.new("SpawnLocation")
		created.Anchored = true
		created.Size = Vector3.new(studs, 0.2, studs)
		created.Position = Vector3.new(studs * 16.5, 0.1, studs * 16.5)
		created.Transparency = 0.6
		created.Parent = workspace
	end
end

return grid
