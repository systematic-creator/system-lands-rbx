--!strict
-- Playtest fixes (12/29): label declutter, notice slot and fighter separation.
local t = require("./harness")
local declutter = require("../../shared/core/declutter")
local separation = require("../../shared/sim/separation")
local x = require("./arena")
local movement = require("../../shared/sim/movement")

t.test("labels that do not overlap stay put", function()
	local boxes = {
		{ id = "a", x = 100, y = 100, w = 80, h = 48, rank = 2 },
		{ id = "b", x = 300, y = 100, w = 80, h = 48, rank = 2 },
	}
	local s = declutter.stack(boxes, 2)
	t.eq(s.a, 0)
	t.eq(s.b, 0)
end)

t.test("a pack of four overlapping labels is stacked apart", function()
	local boxes = {}
	for i = 1, 4 do
		table.insert(boxes, { id = "h" .. i, x = 200 + i * 6, y = 150 + i * 3, w = 170, h = 48, rank = 2 })
	end
	local s = declutter.stack(boxes, 2)
	t.ok(declutter.clear(boxes, s, 2), "no overlaps after stacking")
	local moved = 0
	for _, v in s do
		t.ok(v <= 0, "labels only move up")
		if v < 0 then
			moved += 1
		end
	end
	t.eq(moved, 3, "one label keeps its place")
end)

t.test("party labels keep their place over defeated labels", function()
	local boxes = {
		{ id = "party", x = 200, y = 150, w = 120, h = 48, rank = 3 },
		{ id = "dead", x = 210, y = 150, w = 170, h = 48, rank = 1 },
	}
	local s = declutter.stack(boxes, 2)
	t.eq(s.party, 0)
	t.ok(s.dead < 0)
	t.ok(declutter.clear(boxes, s, 2))
end)

t.test("notice slot sits below the area label and the order strip", function()
	local fs = require("@lune/fs")
	local src = fs.readFile("roblox/client/ui/hud_proto.luau")
	local notice = string.match(src, "Notices get their own slot.-else (%d+)%)")
	t.ok(notice ~= nil, "notice slot found")
	-- Area label: phone y 80, height 44. Order strip: phone y 128, height 44.
	t.ok(tonumber(notice) :: number >= 128 + 44, "notice starts below the strip: " .. tostring(notice))
end)

local function dist(a: any, b: any): number
	return movement.distance(a.mover.x, a.mover.z, b.mover.x, b.mover.z)
end

t.test("overlapping standing fighters are pushed to melee spacing", function()
	local a = x.new()
	local p = x.ally(a, "m1", 10, 10)
	local h = x.foe(a, "h1", "creature.greyroot_hound", 10.1, 10)
	p.mover.moving = true
	separation.apply(a)
	t.ok(dist(p, h) >= separation.MIN - 1e-3, "separated: " .. dist(p, h))
	t.ok(dist(p, h) < 1.5, "still within melee range")
end)

t.test("fighters already at melee range are not moved", function()
	local a = x.new()
	local p = x.ally(a, "m1", 10, 10)
	local h = x.foe(a, "h1", "creature.greyroot_hound", 11.4, 10)
	separation.apply(a)
	t.near(p.mover.x, 10, 1e-6)
	t.near(h.mover.x, 11.4, 1e-6)
end)

t.test("defeated bodies do not push anyone", function()
	local a = x.new()
	local p = x.ally(a, "m1", 10, 10)
	local h = x.foe(a, "h1", "creature.greyroot_hound", 10, 10)
	h.state = "defeated"
	separation.apply(a)
	t.near(p.mover.x, 10, 1e-6)
	t.near(h.mover.x, 10, 1e-6)
end)

t.finish("playtest_spec")
