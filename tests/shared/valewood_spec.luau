--!strict
local t = require("./harness")
local f = require("./fixture")
local tags = require("../../shared/core/tags")
local world = require("../../shared/sim/world")
local worldgen = require("../../shared/sim/worldgen")
local movement = require("../../shared/sim/movement")
local v = require("../../shared/sim/valewood")
local region = require("../../shared/data/cells/region")
local sites = require("../../shared/data/cells/sites")

local w = v.newWorld(77, {})
local terrain = world.terrain(w)

t.test("locations are unique and tagged", function()
	local seen = {}
	for _, l in region.locations do
		t.ok(not seen[l.id], l.id)
		seen[l.id] = true
		for _, id in l.tags do
			t.ok(tags.canonical(f.index, id), id)
		end
	end
	t.eq(#region.locations, 29)
	t.eq(region.byCell["11_1"].id, "loc.vw.gulch_fringe")
end)

t.test("roads reach every settlement", function()
	t.eq(world.tile(w, 13 * 32 + 16, 5 * 32), "ROAD_OPEN")
	t.eq(world.tile(w, 250, 5 * 32 + 16), "ROAD_OPEN")
	t.eq(world.tile(w, 464, 380), "ROAD_OPEN")
end)

t.test("authored cells stay connected", function()
	for key, tpl in v.templates do
		for _, p in tpl.props do
			t.ok(sites.kinds[p.kind], p.kind)
		end
		local cx, cz = world.parseKey(key)
		local c = world.cell(w, cx, cz) :: world.Cell
		t.eq(worldgen.areas(c), if cx == 9 and cz ~= 6 then 2 else 1, key)
	end
end)

t.test("spots and points can be reached", function()
	for id, s in v.spots do
		t.ok(movement.walkable(terrain, s.x, s.z), id)
	end
	for _, p in v.pointList do
		t.ok(world.beside(terrain, p.x, p.z, p.x, p.z) ~= nil, p.id)
	end
end)

t.test("ambush sites have two cover patches", function()
	local n = 0
	for _, l in region.locations do
		if l.ambush then
			n += 1
			local key = world.key(l.cx, l.cz)
			t.eq(#v.templates[key].cover, 2, key)
			for _, s in { "ambush1", "ambush2" } do
				local x, z = v.spot(key .. "/" .. s)
				t.ok(v.covered(w, math.floor(x), math.floor(z)), key)
			end
		end
	end
	t.eq(n, 4)
end)

t.test("low props block walking but not sight, and cleared trees stay cleared", function()
	local p = v.points["pt.fallen_tree"]
	t.eq(world.tile(w, p.x, p.z), "BLOCKED_OBSTACLE")
	t.ok(not v.opaque(w, p.x, p.z))
	t.ok(v.opaque(w, 16 * 32 + 4, 6 * 32 + 3))
	t.eq(world.tile(v.newWorld(77, { [p.id] = true }), p.x, p.z), "ROAD_OPEN")
end)

t.finish("valewood_spec")
