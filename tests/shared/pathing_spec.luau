--!strict
local t = require("./harness")
local pathing = require("../../shared/sim/pathing")
local pathqueue = require("../../shared/sim/pathqueue")
local movement = require("../../shared/sim/movement")

local function box(x: number, z: number): string
	if x < 0 or z < 0 or x > 20 or z > 20 then
		return "BLOCKED_OBSTACLE"
	end
	if x == 10 and z < 15 then
		return "BLOCKED_OBSTACLE"
	end
	return "ROAD_OPEN"
end

t.test("paths go around walls", function()
	local p = assert(pathing.find(box, 5.5, 5.5, 15.5, 5.5))
	local x, z = 5.5, 5.5
	for _, pt in p do
		t.ok(movement.lineClear(box, x, z, pt.x, pt.z))
		x, z = pt.x, pt.z
	end
	t.eq(x, 15.5)
end)

t.test("no corner cutting", function()
	local function corner(x: number, z: number): string
		return if (x == 0 and z == 0) or (x == 1 and z == 1) then "ROAD_OPEN" else "BLOCKED_OBSTACLE"
	end
	t.eq((pathing.find(corner, 0.5, 0.5, 1.5, 1.5)), nil)
end)

t.test("roads are preferred", function()
	local function map(x: number, z: number): string
		if x < 0 or z < 0 or x > 30 or z > 10 then
			return "BLOCKED_OBSTACLE"
		end
		return if z == 5 then "ROAD_OPEN" else "OPEN_GROUND"
	end
	local p = assert(pathing.find(map, 0.5, 4.5, 30.5, 4.5))
	local onRoad = false
	for _, pt in p do
		if math.floor(pt.z) == 5 then
			onRoad = true
		end
	end
	t.ok(onRoad)
end)

t.test("queue serves within budget", function()
	local q = pathqueue.new(box, 1)
	local served = {}
	for i = 1, 3 do
		pathqueue.request(q, 5.5, 5.5, 15.5, 5.5, function(p)
			t.ok(p)
			table.insert(served, i)
		end)
	end
	pathqueue.step(q)
	t.listEq(served, { 1 })
	pathqueue.step(q)
	pathqueue.step(q)
	t.listEq(served, { 1, 2, 3 })
end)

t.finish("pathing_spec")
