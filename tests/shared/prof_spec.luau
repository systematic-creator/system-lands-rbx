--!strict
local t = require("./harness")
local p = require("../../shared/system/proficiencies")
local serde = require("@lune/serde")
local function use(c, i, id, time, target)
	return p.event(
		c,
		{ action = "use", prof = id, seq = i, target = target or "a", now = time or i * 60, success = true }
	)
end
t.test("first success, cumulative thresholds, ranks, cap and display", function()
	local c = {}
	local id = "prof.axes"
	p.event(c, { prof = id, success = false })
	t.eq(c.prof, nil)
	for i = 1, 676 do
		use(c, i, id)
		if i == 1 then
			t.eq(c.prof[id].practice, 1)
		end
		if i == 45 then
			t.eq(p.level(c, id), 3)
		end
		if i == 90 then
			t.eq(p.level(c, id), 4)
		end
	end
	t.eq(c.prof[id].practice, 0)
	t.eq(p.level(c, id), 10)
	t.eq(p.raceLevel(c), 1)
	for i = 677, 691 do
		use(c, i, "prof.bows")
	end
	t.eq(p.raceLevel(c), 2)
	for i, name in
		{
			"Novice",
			"Novice",
			"Apprentice",
			"Apprentice",
			"Apprentice",
			"Journeyman",
			"Journeyman",
			"Journeyman",
			"Expert",
			"Expert",
		}
	do
		t.eq(p.rank(i), name)
	end
end)
t.test("grant only and rolling repeats survive reload", function()
	local c = {}
	use(c, 1, "prof.leadership", 0)
	t.eq(c.prof, nil)
	t.eq(p.grantLeadership(c), true)
	use(c, 2, "prof.leadership", 1)
	use(c, 3, "prof.leadership", 2)
	c = serde.decode("json", serde.encode("json", c))
	t.eq(p.grantLeadership(c), false)
	t.eq(c.prof["prof.leadership"].practice, 0)
	t.eq(use(c, 4, "prof.axes", 59), 0)
	t.eq(use(c, 5, "prof.axes", 59, "b"), 1)
	t.eq(use(c, 6, "prof.axes", 60), 1)
	t.eq(use(c, 7, "prof.axes", 60), 0)
	t.eq(use(c, 8, "prof.loot"), 1)
	t.eq(use(c, 9, "prof.loot"), 0)
end)
t.finish("prof_spec")
