--!strict
local t = require("./harness")
local f = require("./fixture")
local codec = require("../../shared/save/codec")
local schema = require("../../shared/schema/save")
local serialize = require("../../shared/save/serialize")
local play = require("../../shared/api/play")
local party = require("../../shared/sim/party")
local rng = require("../../shared/core/rng")

t.test("codec round trip", function()
	local v = { a = { 1, 2.5, -3 }, b = 'q"\\\n', c = true, d = 4294967295, e = 0.1 }
	local s = codec.encode(v)
	local back = codec.decode(s)
	t.eq(back.b, v.b)
	t.eq(back.e, 0.1)
	t.eq(codec.encode(back), s)
	t.eq((codec.decode('{"a":')), nil)
	t.eq((codec.decode("{} x")), nil)
end)

t.test("20 save and load cycles preserve state", function()
	local st, w = f.world()
	party.control(st.party, nil)
	party.order(st.party, "m2", "Move", 20, 20, nil, false)
	play.step(st, 0.1, {})
	rng.nextU32(w.streams.combat)
	w.base.quests["quest.x"] = { done = true }
	local first = codec.encode(serialize.write(st))
	local text = first
	for _ = 1, 20 do
		local p = codec.decode(text)
		local ok, why = schema.validate(p, f.index)
		t.ok(ok, why)
		local s2 = play.new(f.road)
		serialize.read(s2, f.W1, p)
		text = codec.encode(serialize.write(s2))
	end
	t.eq(text, first)
end)

t.test("missing PERCEPTION loads as 5", function()
	local p = f.payload()
	p.characters.m1.stats.PERCEPTION = nil
	local w = serialize.read(play.new(f.road), f.W1, p)
	t.eq(w.base.characters.m1.stats.PERCEPTION, 5)
end)

t.test("validator rejects bad saves", function()
	local cases: { (any) -> () } = {
		function(p)
			p.header.seed = 0
		end,
		function(p)
			p.quests = nil
		end,
		function(p)
			p.inventories.m1.tallies += 1
		end,
		function(p)
			p.inventories.m1.items[1].def = "item.nope"
		end,
		function(p)
			p.inventories.m1.items[1].qty = 99
		end,
		function(p)
			p.party.members[2] = "ghost"
		end,
		function(p)
			p.rng.combat = nil
		end,
	}
	for i, c in cases do
		local p = f.payload()
		c(p)
		t.ok(not schema.validate(p, f.index), "case " .. i)
	end
end)

t.finish("save_spec")
