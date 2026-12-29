--!strict
-- S1 test area and wiring (B015): a flat 32 x 32 tile area with a road, a wall and three party members.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local play = require(Shared.api.play)
local party = require(Shared.sim.party)
local gridReference = require(script.Parent.grid_reference)

local test = {}

local SIZE = 32
local STUDS = 4

local function baseTerrain(x: number, z: number): string
	if x < 0 or z < 0 or x >= SIZE or z >= SIZE then
		return "BLOCKED_OBSTACLE"
	elseif x == 22 and z >= 6 and z <= 13 then
		return "BLOCKED_OBSTACLE"
	elseif (x >= 15 and x <= 17) or (z >= 15 and z <= 17) then
		return "ROAD_OPEN"
	end
	return "OPEN_GROUND"
end

local function block(
	parent: Instance,
	name: string,
	x0: number,
	z0: number,
	x1: number,
	z1: number,
	h: number,
	color: Color3
)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Size = Vector3.new((x1 - x0) * STUDS, h, (z1 - z0) * STUDS)
	p.Position = Vector3.new((x0 + x1) / 2 * STUDS, h / 2, (z0 + z1) / 2 * STUDS)
	p.Color = color
	p.Material = Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function terrain(x: number, z: number): string
	-- The S0 scale marker occupies tile (4, 4).
	if x == 4 and z == 4 then
		return "BLOCKED_OBSTACLE"
	end
	return baseTerrain(x, z)
end

function test.area()
	gridReference.build(workspace)
	local folder = Instance.new("Folder")
	folder.Name = "S1TestArea"
	local roadColor = Color3.fromRGB(176, 150, 110)
	local a = block(folder, "RoadNS", 15, 0, 18, SIZE, 0.06, roadColor)
	local b = block(folder, "RoadEW", 0, 15, SIZE, 18, 0.08, roadColor)
	a.Transparency, b.Transparency = 0.35, 0.35
	a.CanQuery, b.CanQuery = false, false
	block(folder, "Wall", 22, 6, 23, 14, 8, Color3.fromRGB(120, 120, 125))
	folder.Parent = workspace
end

function test.empty(_seed: number): any
	return play.new(terrain)
end

function test.populate(st: any)
	party.add(st.party, "m1", "Leader", 16.5, 16.5)
	party.add(st.party, "m2", "Ally 1", 15.5, 18)
	party.add(st.party, "m3", "Ally 2", 17.5, 18)
	party.control(st.party, "m1")
end

return test
