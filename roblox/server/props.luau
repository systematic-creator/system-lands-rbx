--!strict
-- Primitive props for nodes and lookouts (B027). Models carry only an entity ID, never gameplay tags.

local CollectionService = game:GetService("CollectionService")

local props = {}
local S = 4

local function piece(
	parent: Instance,
	shape: Enum.PartType,
	size: Vector3,
	cf: CFrame,
	color: Color3,
	mat: Enum.Material?
): Part
	local p = Instance.new("Part")
	p.Shape = shape
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = mat or Enum.Material.SmoothPlastic
	p.Parent = parent
	return p
end

local function column(parent: Instance, at: Vector3, height: number, width: number, color: Color3): Part
	return piece(
		parent,
		Enum.PartType.Cylinder,
		Vector3.new(height, width, width),
		CFrame.new(at + Vector3.new(0, height / 2, 0)) * CFrame.Angles(0, 0, math.pi / 2),
		color,
		Enum.Material.Wood
	)
end

local function canopy(p: Part)
	p.CanQuery = true
	CollectionService:AddTag(p, "SL_Occluder")
end

local SMALL: { [string]: { size: Vector3, color: Color3 } } = {
	["node.berry_bush"] = { size = Vector3.new(3, 3, 3), color = Color3.fromRGB(150, 40, 80) },
	["node.fiber_plant"] = { size = Vector3.new(1.5, 3, 1.5), color = Color3.fromRGB(210, 200, 110) },
	["node.field_herb"] = { size = Vector3.new(2, 1.5, 2), color = Color3.fromRGB(120, 200, 220) },
	["node.stone_deposit"] = { size = Vector3.new(4, 3, 4), color = Color3.fromRGB(120, 120, 125) },
	["node.shore_stones"] = { size = Vector3.new(3, 1, 3), color = Color3.fromRGB(140, 140, 145) },
	["node.fishing_spot"] = { size = Vector3.new(3, 0.4, 3), color = Color3.fromRGB(230, 240, 255) },
}

function props.build(key: string, o: any, depleted: boolean, parent: Instance): Model
	local m = Instance.new("Model")
	m.Name = o.id
	m:SetAttribute("EntityId", key .. "/" .. o.id)
	CollectionService:AddTag(m, "SL_Interactable")
	local at = Vector3.new((o.x + 0.5) * S, 0, (o.z + 0.5) * S)
	local bark = Color3.fromRGB(100, 72, 48)
	if o.def == "node.tree" or o.def == "node.tree_alder" then
		if depleted then
			column(m, at, 1.5, 2.5, bark)
		else
			local scale = if o.age == "age.ancient" then 1.8 elseif o.age == "age.old" then 1.3 else 1
			local h = 8 * scale
			column(m, at, h, 2 * scale, bark)
			local leaf = if o.def == "node.tree"
				then Color3.fromRGB(50, 100, 45)
				else Color3.fromRGB(90, 130, 60)
			local d = 9 * scale
			canopy(
				piece(
					m,
					Enum.PartType.Ball,
					Vector3.new(d, d, d),
					CFrame.new(at + Vector3.new(0, h + d * 0.3, 0)),
					leaf,
					Enum.Material.Grass
				)
			)
		end
	else
		local look = SMALL[o.def] or { size = Vector3.new(3, 2, 3), color = bark }
		local size = if depleted then Vector3.new(look.size.X, 0.4, look.size.Z) else look.size
		local color = if depleted then look.color:Lerp(Color3.fromRGB(90, 80, 70), 0.7) else look.color
		piece(m, Enum.PartType.Block, size, CFrame.new(at + Vector3.new(0, size.Y / 2, 0)), color)
	end
	m.Parent = parent
	return m
end

function props.lookout(l: any, parent: Instance)
	local at = Vector3.new((l.x + 0.5) * S, 0, (l.z + 0.5) * S)
	column(parent, at, 14, 2, Color3.fromRGB(100, 72, 48))
	piece(
		parent,
		Enum.PartType.Block,
		Vector3.new(4, 2.5, 0.4),
		CFrame.new(at + Vector3.new(2, 12.5, 0)),
		Color3.fromRGB(240, 200, 40)
	)
end

return props
