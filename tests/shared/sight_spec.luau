--!strict
local t = require("./harness")
local sight = require("../../shared/sim/stealth/sight")

local function open()
	return sight.field(function()
		return false
	end)
end
local o = { x = 0.5, z = 0.5, fx = 1, fz = 0 }
local function see(f: any, dx: number, dz: number, gait: string?): boolean
	return (sight.sees(f, o, { x = 0.5 + dx, z = 0.5 + dz, fx = 1, fz = 0, gait = gait or "walk" }, 1, false))
end
t.test("ranges", function()
	t.eq(sight.range(1, false, false), 8)
	t.eq(sight.range(1, true, false), 6)
	t.near(sight.range(sight.factor(4), false, false), 8.8, 1e-9)
	t.near(sight.range(sight.factor(-4), true, false), 5.4, 1e-9)
	t.eq(sight.range(sight.factor(30), false, true), 12)
	t.eq(sight.range(sight.factor(10), true, true), 9.5)
	local f = open()
	t.ok(see(f, 7.9, 0) and not see(f, 8.1, 0))
	f.dark = true
	t.ok(see(f, 5.9, 0) and not see(f, 6.1, 0))
	table.insert(f.lights, { x = 8, z = 0.5 })
	t.ok(see(f, 7, 0))
end)
t.test("cone and close awareness", function()
	local f = open()
	t.ok(see(f, 3, 4) and not see(f, 1, 4))
	t.ok(see(f, -1, 0, "walk") and not see(f, -1, 0, "sneak"))
end)
t.test("blockers, cover and steam", function()
	local f = sight.field(function(x, z)
		return x == 3 and z == 0
	end)
	t.ok(not see(f, 6, 0))
	t.ok(sight.crosses(function(x, z)
		return (x == 1 and z == 0) or (x == 0 and z == 1)
	end, 0.5, 0.5, 1.5, 1.5, false))
	local g = open()
	g.cover = function()
		return true
	end
	t.ok(not see(g, 4, 0, "sneak") and see(g, 4, 0, "walk") and see(g, 1.8, 0, "sneak"))
	local h = open()
	h.steam = function(x, _z)
		return x == 0
	end
	t.ok(not see(h, 1, 0))
end)
t.finish("sight_spec")
