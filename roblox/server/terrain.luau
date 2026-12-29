--!strict
-- Builds ground, water, roads and walls for one cell from merged rectangles (B027).

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local biomes = require(ReplicatedStorage:WaitForChild("Shared").data.biomes)

local terrain = {}
local S = 4

local LOOK: { [string]: { color: Color3, mat: Enum.Material } } = {
	ROAD_OPEN = { color = Color3.fromRGB(176, 150, 110), mat = Enum.Material.Ground },
	WATER_BLOCKED = { color = Color3.fromRGB(40, 90, 150), mat = Enum.Material.Glass },
	FORD_OPEN = { color = Color3.fromRGB(130, 160, 165), mat = Enum.Material.Pebble },
}

function terrain.block(
	parent: Instance,
	name: string,
	x0: number,
	z0: number,
	x1: number,
	z1: number,
	y0: number,
	y1: number,
	color: Color3,
	mat: Enum.Material
): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Size = Vector3.new((x1 - x0) * S, y1 - y0, (z1 - z0) * S)
	p.Position = Vector3.new((x0 + x1) / 2 * S, (y0 + y1) / 2, (z0 + z1) / 2 * S)
	p.Color = color
	p.Material = mat
	p.Parent = parent
	return p
end

function terrain.build(cell: any, parent: Instance)
	local ox, oz = cell.cx * 32, cell.cz * 32
	local solid: { [number]: boolean } = {}
	for _, o in cell.objects do
		solid[(o.z - oz) * 32 + (o.x - ox) + 1] = true
	end
	for _, l in cell.lookouts do
		solid[(l.z - oz) * 32 + (l.x - ox) + 1] = true
	end
	local function kind(lx: number, lz: number): string
		local i = lz * 32 + lx + 1
		if cell.under and cell.under[i] then
			return cell.under[i]
		end
		return if solid[i] then "OPEN_GROUND" else cell.tiles[i]
	end
	local g = biomes.defs[cell.biome].ground
	local ground = Color3.fromRGB(g[1], g[2], g[3])
	-- Greedy merge: widen a run, then extend it downward.
	local done: { [number]: boolean } = {}
	for lz = 0, 31 do
		for lx = 0, 31 do
			if done[lz * 32 + lx] then
				continue
			end
			local k = kind(lx, lz)
			local w = 1
			while lx + w < 32 and not done[lz * 32 + lx + w] and kind(lx + w, lz) == k do
				w += 1
			end
			local h = 1
			while lz + h < 32 do
				local same = true
				for i = 0, w - 1 do
					if done[(lz + h) * 32 + lx + i] or kind(lx + i, lz + h) ~= k then
						same = false
						break
					end
				end
				if not same then
					break
				end
				h += 1
			end
			for a = 0, w - 1 do
				for b = 0, h - 1 do
					done[(lz + b) * 32 + lx + a] = true
				end
			end
			local x0, z0, x1, z1 = ox + lx, oz + lz, ox + lx + w, oz + lz + h
			if k == "BLOCKED_OBSTACLE" then
				local wall = terrain.block(
					parent,
					"Wall",
					x0,
					z0,
					x1,
					z1,
					0,
					9,
					Color3.fromRGB(130, 110, 90),
					Enum.Material.WoodPlanks
				)
				wall.CanQuery = true
				CollectionService:AddTag(wall, "SL_Occluder")
			elseif k == "OPEN_GROUND" then
				terrain.block(parent, "Ground", x0, z0, x1, z1, -2, 0, ground, Enum.Material.Grass)
			else
				local look = LOOK[k] or LOOK.ROAD_OPEN
				local top = if k == "WATER_BLOCKED" then -1 elseif k == "FORD_OPEN" then -0.3 else 0
				terrain.block(parent, k, x0, z0, x1, z1, -3, top, look.color, look.mat)
			end
		end
	end
	for _, r in cell.roofs do
		terrain.block(
			parent,
			"Floor",
			r.x0,
			r.z0,
			r.x1 + 1,
			r.z1 + 1,
			-2,
			0.05,
			Color3.fromRGB(110, 90, 70),
			Enum.Material.Wood
		)
		local roof = terrain.block(
			parent,
			"Roof",
			r.x0,
			r.z0,
			r.x1 + 1,
			r.z1 + 1,
			9,
			10,
			Color3.fromRGB(120, 60, 50),
			Enum.Material.Slate
		)
		CollectionService:AddTag(roof, "SL_Roof")
	end
end

return terrain
