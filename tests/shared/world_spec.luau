--!strict
local t = require("./harness")
local world = require("../../shared/sim/world")
local worldgen = require("../../shared/sim/worldgen")

t.test("cell coordinates", function()
	local cx, cz = world.cellOf(33, 64)
	t.eq(world.key(cx, cz), "1_2")
	local a, b = world.parseKey("19_11")
	t.eq(a + b, 30)
end)

t.test("generation is deterministic and seed-dependent", function()
	local a, b, c = worldgen.generate(5, 4, 3), worldgen.generate(5, 4, 3), worldgen.generate(6, 4, 3)
	t.eq(table.concat(a.tiles), table.concat(b.tiles))
	t.ok(table.concat(a.tiles) ~= table.concat(c.tiles))
end)

t.test("fixed geography", function()
	local w = worldgen.newWorld(1)
	t.eq(world.tile(w, 3, 100), "WATER_BLOCKED")
	t.eq(world.tile(w, 300, 208), "ROAD_OPEN")
	t.eq(world.tile(w, 302, 100), "WATER_BLOCKED")
	t.eq(world.tile(w, -1, 0), "BLOCKED_OBSTACLE")
	local ford = 0
	for _, k in (world.cell(w, 9, 8) :: world.Cell).tiles do
		if k == "FORD_OPEN" then
			ford += 1
		end
	end
	t.eq(ford, 24)
end)

t.test("walkable tiles connect and stone is plentiful", function()
	local stone = 0
	for cx = 0, 19 do
		for cz = 0, 11 do
			local c = worldgen.generate(77, cx, cz)
			local expected = if cx == 9 and cz ~= 6 and cz ~= 8 then 2 else 1
			t.eq(worldgen.areas(c), expected, c.key)
			for _, o in c.objects do
				if o.def == "node.stone_deposit" then
					stone += 1
				end
			end
		end
	end
	t.ok(stone >= 40)
end)

t.finish("world_spec")
