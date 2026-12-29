--!strict
-- Tests for the pure parts of the S1 client: camera math, bindings, router and reticle (B010-B013).

local t = require("../shared/harness")
local blend = require("../../roblox/client/camera/blend")
local bindings = require("../../roblox/client/input/bindings")
local router = require("../../roblox/client/input/router")
local reticle = require("../../roblox/client/input/reticle")

t.test("camera blend never exceeds 0.5 s", function()
	local b = blend.new(2)
	t.eq(b.duration, 0.5)
	blend.start(b)
	t.near(blend.step(b, 0.25), 0.5, 1e-9)
	t.eq(blend.step(b, 0.25), 1)
	t.ok(blend.done(b))
	local cut = blend.new(0)
	blend.start(cut)
	t.ok(blend.done(cut))
end)

t.test("zoom distance shows the requested tiles", function()
	local d = blend.distanceFor(16, 4, 90, 2)
	t.near(d, 16, 1e-6)
end)

t.test("pan is limited to 24 tiles from the nearest member", function()
	local x, z = blend.clampPan(100, 0, { { x = 0, z = 0 }, { x = 50, z = 0 } }, 24)
	t.near(x, 74, 1e-9)
	t.eq(z, 0)
end)

t.test("stick directions follow camera yaw", function()
	local x, z = blend.toWorld(0, 0, 1)
	t.near(x, 0, 1e-9)
	t.near(z, -1, 1e-9)
	x, z = blend.toWorld(math.pi / 2, 0, 1)
	t.near(x, -1, 1e-9)
	t.near(blend.snapYaw(1.4), math.pi / 2, 1e-9)
end)

t.test("bindings follow spec 3.18", function()
	t.eq(bindings.action("direct", "DPadDown"), "pause")
	t.eq(bindings.action("top", "DPadDown"), "pause")
	t.eq(bindings.action("top", "ButtonX"), "orders")
	t.eq(bindings.action("direct", "ButtonR3"), "toggleFirst")
	t.eq(bindings.action("direct", "ButtonStart"), nil)
	t.ok(bindings.direct.ButtonStart == nil and bindings.top.ButtonStart == nil)
end)

t.test("router dispatch and cycles", function()
	local r = router.new(function()
		return "top"
	end)
	local n = 0
	router.on(r, "go", function()
		n += 1
	end)
	t.ok(router.fire(r, "go"))
	t.ok(not router.fire(r, "missing"))
	r.blocked = true
	t.ok(not router.fire(r, "go"))
	t.eq(n, 1)
	t.eq(router.nextSpeed(5), 1)
	t.eq(router.cycle({ "a", "b", "c" }, "a", -1), "c")
end)

t.test("reticle snapping and picking", function()
	local x, z = reticle.snapped(3.2, 7.9)
	t.eq(x, 3.5)
	t.eq(z, 7.5)
	t.eq(reticle.pick({ { id = "a", x = 1, z = 1 } }, 1.2, 1, 0.8), "a")
	local c = reticle.new()
	c.x = 10
	local px = reticle.follow(c, 0, 0, 10)
	t.near(px, 7, 1e-9)
end)

t.finish("camera_input_spec")
