--!strict
local t = require("./harness")
local p = require("../../shared/system/proficiencies")
local serde = require("@lune/serde")
t.test("resolved events, per group and encounter, throttle and exclusions", function()
	local c, m = {}, {}
	local e = {
		performer = "a",
		target = "x",
		group = "g",
		encounter = "1",
		success = true,
		seq = 0,
		now = 0,
		prof = "prof.tracking",
	}
	local function fire(action)
		e.seq += 1
		e.action = action
		return p.event(c, e, m)
	end
	for _, action in { "toggle_sneak", "carry", "set_down" } do
		fire(action)
	end
	t.eq(c.prof, nil)
	for _, action in { "unseen_exit", "unseen_passage", "ambush_opener", "knockout", "road_unseen" } do
		t.eq(fire(action), 1)
		m = serde.decode("json", serde.encode("json", m))
		t.eq(fire(action), 0)
	end
	t.eq(c.prof["prof.stealth"].practice, 5)
	t.eq(c.prof["prof.tracking"], nil)
	e.group = "b"
	fire("knockout")
	e.encounter = "2"
	fire("knockout")
	e.encounter = "3"
	t.eq(fire("knockout"), 0)
	e.now = 60
	e.difficulty = "Trivial"
	t.eq(fire("knockout"), 0)
	e.difficulty = "Challenging"
	t.eq(fire("knockout"), 2)
	t.eq(c.prof["prof.stealth"].practice, 8)
	fire("road_spotted")
	t.eq(c.prof["prof.observation"].practice, 1)
end)
t.test("noise and concealment", function()
	local c = {}
	t.eq(p.sneakNoise(c), 1.5)
	c.prof = { ["prof.stealth"] = { level = 10 } }
	t.eq(p.sneakNoise(c), 1.05)
	c.stats = { AGILITY = 8, DEX = 6 }
	t.near(p.concealment(c), 11.4, 0.00001)
	t.near(p.sneakNoise(c), 0.99, 0.00001)
	t.eq(p.sneakNoise(c, true), 0.75)
end)
t.finish("stealth_prof_spec")
