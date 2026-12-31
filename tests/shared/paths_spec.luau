--!strict
local t = require("./harness")
local p = require("../../shared/system/paths")
local slots = require("../../shared/system/slots")
local serde = require("@lune/serde")
local a, b, k = "path.builder.basic", "path.bushcraft.basic", "path.hunter.class"
local function setup()
	local c = {}
	p.unlock(c, a, "Profession")
	p.unlock(c, b, "Profession")
	p.unlock(c, k, "Class")
	return c
end
local source = { action = "build" }
local def = { sources = { source, source } }
local defs = { [a] = def, [b] = def, [k] = def }
local function build(c, i, d)
	return p.event(
		c,
		{ action = "build", target = "site", success = true, seq = i, now = i * 60, difficulty = d },
		defs
	)
end
t.test("slots, dormancy and locks", function()
	local c = setup()
	local s = c.paths
	t.eq(#slots.available(s), 5)
	t.eq(slots.change(s, "class", a, 0), false)
	t.eq(slots.change(s, "shared1", k, 0), false)
	t.eq(slots.change(s, "profession", a, 0), false)
	t.eq(slots.change(s, "shared1", a, 0, true), false)
	slots.change(s, "shared1", a, 0)
	for i = 1, 12 do
		build(c, i)
	end
	t.eq(slots.change(s, "shared1", b, 720), true)
	c = serde.decode("json", serde.encode("json", c))
	s = c.paths
	build(c, 13)
	t.eq(s.rows[a].steps, 10)
	t.eq(s.rows[a].dormant, true)
	t.eq(slots.change(s, "shared1", a, 1319), false)
	t.eq(slots.change(s, "shared1", nil, 1320), true)
	t.eq(slots.change(s, "shared1", a, 1320), true)
	t.eq(slots.change(s, "shared2", a, 1320), false)
end)
t.test("fan out once, gates, class and completion", function()
	local c = setup()
	local s = c.paths
	slots.change(s, "shared1", a, 0)
	slots.change(s, "shared2", b, 0)
	slots.change(s, "class", k, 0)
	build(c, 1, "Trivial")
	build(c, 2, "Challenging")
	build(c, 2, "Challenging")
	build(c, 3, "Dangerous")
	t.eq(s.rows[a].steps, 5)
	t.eq(s.rows[b].steps, 5)
	t.eq(s.rows[k].steps, 0)
	for i = 4, 58 do
		build(c, i)
	end
	t.eq(s.rows[a].tier, 3)
	t.eq(s.profession, true)
	for i = 59, 105 do
		build(c, i)
	end
	t.eq(s.rows[a].steps, 100)
	t.eq(s.rows[a].tier, 3)
	c.prof = { ["prof.construction"] = { level = 4 } }
	for i = 106, 155 do
		build(c, i)
	end
	t.eq(s.rows[a].completed, true)
	t.eq(s.active.shared1, nil)
	t.eq(slots.change(s, "shared1", a, 9999), false)
	local tiers, left = p.insight(c, 105)
	t.eq(#tiers, 5)
	t.eq(left, 5)
	t.eq(s.active.class, nil)
	t.eq(#slots.available(s), 7)
end)
t.test("Quiet Step holds below III and opener replaces hit", function()
	local c = setup()
	local q, l = "path.quiet_step.basic", "path.lone_hunt.basic"
	p.unlock(c, q, "Profession")
	p.unlock(c, l, "Solo")
	slots.change(c.paths, "shared1", q, 0)
	slots.change(c.paths, "shared2", l, 0)
	local m = {}
	for i = 1, 61 do
		p.event(c, {
			action = "ambush_opener",
			solo = true,
			enemyBudget = 2,
			success = true,
			target = "x",
			performer = "a",
			group = "g",
			encounter = i,
			seq = i,
			now = i * 60,
		}, {}, m)
	end
	t.eq(c.paths.rows[q].steps, 60)
	t.eq(c.paths.rows[q].tier, 2)
	t.eq(c.paths.rows[l].steps, 61)
	t.eq(c.paths.profession, nil)
	t.eq(#m.paid, 32)
end)
t.test("first passage and assisted stealth sources", function()
	local c = setup()
	local trail, party = "path.trailwise.basic", "path.shieldmates.basic"
	p.unlock(c, trail, "General")
	p.unlock(c, party, "Party")
	slots.change(c.paths, "shared1", trail, 0)
	slots.change(c.paths, "shared2", party, 0)
	local m = {}
	for i, action in { "unseen_passage", "unseen_passage", "knockout", "distraction", "distraction" } do
		local e = {
			action = action,
			success = true,
			target = "x",
			performer = "a",
			group = "g",
			encounter = i,
			seq = i,
			now = i,
			firstPassage = i == 1,
			assistsAmbush = i < 5,
			checkDifficulty = 5,
		}
		p.event(c, e, {}, m)
	end
	t.eq(c.paths.rows[trail].steps, 1)
	t.eq(c.paths.rows[party].steps, 2)
end)
t.finish("paths_spec")
