--!strict
-- Tests for the clock and movement (B008).

local t = require("./harness")
local clock = require("../../shared/sim/time")
local movement = require("../../shared/sim/movement")

local function road(_x: number, _z: number): string
	return "ROAD_OPEN"
end
local function grass(_x: number, _z: number): string
	return "OPEN_GROUND"
end
-- A wall along x = 5 from z = 0 to 9.
local function walled(x: number, z: number): string
	return if x == 5 and z >= 0 and z < 10 then "BLOCKED_OBSTACLE" else "ROAD_OPEN"
end

t.test("world starts at 07:00 on Spring 1, Year 1", function()
	local c = clock.calendar(0)
	t.eq(c.hour, 7)
	t.eq(c.minute, 0)
	t.eq(clock.label(0), "Spring 1, Year 1 — Day")
end)

t.test("calendar rolls over seasons and years", function()
	t.eq(clock.calendar(14 * 1200).season, "Summer")
	t.eq(clock.calendar(14 * 1200).day, 1)
	local c = clock.calendar(56 * 1200)
	t.eq(c.year, 2)
	t.eq(c.season, "Spring")
	t.eq(clock.calendar(25).minute, 30)
end)

t.test("day phases", function()
	t.eq(clock.phaseAt(4.9), "Night")
	t.eq(clock.phaseAt(5), "Dawn")
	t.eq(clock.phaseAt(6), "Day")
	t.eq(clock.phaseAt(19), "Dusk")
	t.eq(clock.phaseAt(20), "Night")
end)

t.test("speeds and pause", function()
	local c = clock.new()
	t.ok(clock.setSpeed(c, 5))
	t.ok(not clock.setSpeed(c, 3))
	clock.pause(c)
	clock.advance(c, 60)
	t.eq(c.elapsed, 0)
	t.eq(clock.stepsPerTick(c), 0)
	clock.resume(c)
	t.eq(c.speed, 5)
	clock.forceNormal(c)
	t.eq(c.speed, 1)
	clock.pause(c)
	clock.forceNormal(c)
	t.ok(clock.isPaused(c))
end)

t.test("walk, sprint, sneak and terrain speeds", function()
	local m = movement.new(0.5, 0.5)
	t.near(movement.speed(m, road), 3, 1e-9)
	t.near(movement.speed(m, grass), 3 / 1.35, 1e-9)
	m.sprinting = true
	t.near(movement.speed(m, road), 4.2, 1e-9)
	m.canSprint = false
	t.near(movement.speed(m, road), 3, 1e-9)
	m.sneaking = true
	t.near(movement.speed(m, road), 1.5, 1e-9)
	t.ok(not movement.isTraversable("WATER_BLOCKED"))
	t.ok(movement.isTraversable("FORD_OPEN"))
end)

t.test("group moves at the slowest speed", function()
	local a, b = movement.new(0, 0), movement.new(0, 0)
	b.loadMult = 0.6
	t.near(movement.groupSpeed({ a, b }, road), 1.8, 1e-9)
end)

t.test("path following arrives exactly", function()
	local m = movement.new(0, 0)
	movement.setPath(m, { { x = 1, z = 0 }, { x = 1, z = 1 } })
	t.near(movement.followPath(m, 3, 0.5), 1.5, 1e-9)
	t.near(m.z, 0.5, 1e-9)
	movement.followPath(m, 3, 1)
	t.eq(m.z, 1)
	t.ok(not movement.hasPath(m))
end)

t.test("steering stops at walls and slides", function()
	local m = movement.new(4.5, 4.5)
	for _ = 1, 20 do
		movement.steer(m, walled, 1, 0, 3, 0.1)
	end
	t.ok(m.x < 5)
	movement.steer(m, walled, 0.7, 0.7, 3, 0.5)
	t.ok(m.x < 5 and m.z > 4.5)
end)

t.test("direct pather refuses blocked lines", function()
	local p = movement.directPather(walled)
	t.ok(p(2.5, 2.5, 8.5, 2.5) == nil)
	t.ok(p(2.5, 12.5, 8.5, 12.5) ~= nil)
end)

t.finish("movement_spec")
