--!strict
-- Primitive scenery for authored Valewood sites (B070, B071).

local CollectionService = game:GetService("CollectionService")
local terrain = require(script.Parent.terrain)

local scenery = {}

local function look(h: number, r: number, g: number, b: number, mat: Enum.Material, inset: number?): any
	return { h = h, color = Color3.fromRGB(r, g, b), mat = mat, inset = inset or 0 }
end
local M = Enum.Material
local LOOKS: { [string]: any } = {
	wall = look(9, 130, 110, 90, M.WoodPlanks),
	ruin = look(6, 95, 90, 85, M.Slate),
	concord = look(7, 150, 165, 170, M.Marble),
	tent = look(6, 150, 120, 85, M.Fabric, 0.1),
	shed = look(8, 105, 80, 55, M.WoodPlanks),
	rock = look(7, 110, 110, 115, M.Slate, 0.1),
	crate = look(3, 150, 110, 65, M.Wood, 0.1),
	well = look(3, 125, 125, 130, M.Cobblestone),
	stall = look(3.5, 160, 120, 70, M.WoodPlanks),
	cart = look(3.5, 120, 85, 50, M.Wood, 0.1),
	fence = look(3, 140, 105, 70, M.Wood, 0.35),
	frame = look(4, 185, 150, 100, M.Wood, 0.3),
	log = look(2, 100, 72, 48, M.Wood, 0.2),
	roots = look(3, 85, 65, 45, M.Wood, 0.1),
	waymark = look(4, 135, 135, 130, M.Slate, 0.25),
	sign = look(4, 150, 110, 65, M.Wood, 0.35),
	post = look(5, 100, 72, 48, M.Wood, 0.38),
	fire = look(2, 240, 130, 40, M.Neon, 0.2),
	bed = look(1.2, 170, 80, 70, M.Fabric, 0.1),
	bedroll = look(0.5, 90, 110, 150, M.Fabric, 0.15),
	field = look(0.4, 110, 80, 50, M.Ground),
	-- Interaction points.
	bundle = look(1.5, 200, 170, 110, M.Fabric, 0.2),
	stone = look(1, 150, 150, 150, M.Slate, 0.1),
	tracks = look(0.15, 90, 65, 40, M.Ground, 0.1),
	cache = look(2, 190, 140, 60, M.Wood, 0.2),
	fallen = look(3, 100, 72, 48, M.Wood, 0.1),
	book = look(0.6, 60, 110, 200, M.Fabric, 0.25),
	bench = look(3, 165, 125, 80, M.WoodPlanks, 0.05),
	notices = look(5, 220, 205, 160, M.Wood, 0.3),
	leaves = look(0.3, 230, 170, 60, M.Grass),
	goods = look(1.2, 170, 140, 90, M.Fabric, 0.15),
}

local function put(parent: Instance, kind: string, r: any): Part
	local l = LOOKS[kind] or LOOKS.crate
	local i = l.inset
	local p =
		terrain.block(parent, kind, r.x0 + i, r.z0 + i, r.x1 + 1 - i, r.z1 + 1 - i, 0, l.h, l.color, l.mat)
	if l.h >= 6 then
		p.CanQuery = true
		CollectionService:AddTag(p, "SL_Occluder")
	end
	return p
end

function scenery.point(parent: Instance, pt: any): Part
	return put(parent, pt.look, pt.block or { x0 = pt.x, z0 = pt.z, x1 = pt.x, z1 = pt.z })
end

-- live(pt) says whether a point is still there.
function scenery.build(
	cell: any,
	points: { any },
	live: (any) -> boolean,
	parent: Instance,
	out: { [string]: any }
)
	for _, r in cell.props do
		put(parent, r.kind, r)
	end
	for _, r in cell.brush do
		local p = terrain.block(
			parent,
			"Brush",
			r.x0,
			r.z0,
			r.x1 + 1,
			r.z1 + 1,
			0,
			3,
			Color3.fromRGB(40, 95, 50),
			M.Grass
		)
		p.Transparency = 0.45
	end
	for _, pt in points do
		if pt.key == cell.key and live(pt) then
			out[pt.id] = scenery.point(parent, pt)
		end
	end
end

return scenery
