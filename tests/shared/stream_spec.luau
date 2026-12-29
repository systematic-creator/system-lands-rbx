--!strict
local t = require("./harness")
local stream = require("../../shared/sim/stream")
local worldgen = require("../../shared/sim/worldgen")

t.test("loads the 3x3 nearest first", function()
	local s = stream.new(worldgen.newWorld(1))
	local load = stream.update(s, { { 5, 5 } })
	t.eq(#load, 9)
	t.eq(load[1], "5_5")
	t.eq(#(stream.update(s, { { 5, 5 } })), 0)
end)

t.test("crossing a border 10 times does not thrash", function()
	local s = stream.new(worldgen.newWorld(1))
	stream.update(s, { { 5, 5 } })
	stream.update(s, { { 6, 5 } })
	for i = 1, 10 do
		local load, drop = stream.update(s, { { 5 + i % 2, 5 } })
		t.eq(#load + #drop, 0)
	end
	local _, drop = stream.update(s, { { 10, 5 } })
	t.eq(#drop, 12)
end)

t.test("edges, split parties and tiers", function()
	local s = stream.new(worldgen.newWorld(1))
	t.eq(#(stream.update(s, { { 0, 0 }, { 10, 5 } })), 13)
	t.eq(stream.tier(6, 5, { { 5, 5 } }), "full")
	t.eq(stream.tier(7, 5, { { 5, 5 } }), "reduced")
	t.eq(stream.tier(8, 5, { { 5, 5 } }), "abstract")
end)

t.finish("stream_spec")
