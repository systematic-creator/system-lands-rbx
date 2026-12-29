--!strict
-- Valewood roads (B070, spec 4.2). Each segment is an axis-aligned run in global tiles, 3 tiles wide.

local roads: any = {}
roads.segments = {
	{ 80, 208, 639, 208 },
	{ 208, 208, 208, 176 },
	{ 208, 176, 272, 176 },
	{ 272, 176, 272, 208 },
	{ 336, 208, 336, 236 },
	{ 336, 216, 400, 216 },
	{ 336, 208, 336, 216 },
	{ 400, 208, 400, 216 },
	{ 432, 208, 432, 144 },
	{ 432, 144, 400, 144 },
	{ 400, 144, 400, 112 },
	{ 432, 144, 464, 144 },
	{ 464, 144, 464, 112 },
	{ 432, 208, 432, 240 },
	{ 528, 208, 528, 272 },
	{ 464, 208, 464, 383 },
	{ 336, 208, 336, 0 },
}

-- Segments bucketed by cell, so generation only tests nearby roads.
roads.byCell = {}
for _, s in roads.segments do
	local x0, x1 = math.min(s[1], s[3]) - 1, math.max(s[1], s[3]) + 1
	local z0, z1 = math.min(s[2], s[4]) - 1, math.max(s[2], s[4]) + 1
	for cx = x0 // 32, x1 // 32 do
		for cz = z0 // 32, z1 // 32 do
			local k = cx .. "_" .. cz
			roads.byCell[k] = roads.byCell[k] or {}
			table.insert(roads.byCell[k], { x0, z0, x1, z1 })
		end
	end
end

return roads
