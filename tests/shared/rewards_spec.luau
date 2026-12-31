--!strict
local t = require("./harness")
local rewards = require("../../shared/system/rewards")
local perks = require("../../shared/system/perks")
local paths = require("../../shared/system/paths")
local serde = require("@lune/serde")

local function reload(c)
	return serde.decode("json", serde.encode("json", c))
end

t.test("old character, repeated Class tier and independent stat caps", function()
	local c = reload({ kind = "player", stats = { PERCEPTION = 8 }, usp = 2 })
	local id = "path.hunter.class"
	paths.unlock(c, id, "Class")
	c.paths.active.class = id
	local reached = paths.insight(c, 20)
	local defs = { [id] = { { { id = "first", stat = "PERCEPTION", points = 5 } } } }
	rewards.reached(c, reached, defs)
	rewards.reached(c, reached, defs)
	rewards.grant(c, "extra", { stat = "PERCEPTION" })
	c = reload(c)
	rewards.reached(c, reached, defs)
	t.eq(rewards.grant(c, "extra", { stat = "PERCEPTION" }), false)
	t.eq(c.stats.PERCEPTION, 13)
	t.eq(c.usp, 3)
	rewards.grant(c, "strength", { stat = "STR", points = 6 })
	t.eq(c.stats.STR, 10)
	t.eq(c.usp, 4)
end)

t.test("postpone choices and bank seeds across reloads", function()
	local c = reload({})
	local options = { "a", "b", "c", "d" }
	local defs = { a = { usp = 2 }, b = { skill = "skill.test" }, d = { usp = 5 } }
	for _, kind in { "Choice", "Seed" } do
		t.eq(rewards.grant(c, kind, { kind = kind, options = options }), true)
	end
	c = reload(c)
	t.eq(c.usp, nil)
	t.eq(#c.paths.pending.Choice, 3)
	t.eq(#c.paths.banked.Seed, 3)
	t.eq(rewards.grant(c, "Seed", defs.a), false)
	t.eq(rewards.claim(c, "Choice", "d", defs), false)
	t.eq(rewards.claim(c, "Choice", "a", defs), true)
	t.eq(rewards.claim(c, "Seed", "b", defs), true)
	c = reload(c)
	t.eq(rewards.claim(c, "Choice", "a", defs), false)
	t.eq(rewards.grant(c, "Seed", defs.a), false)
	t.eq(c.usp, 2)
	t.eq(c.skills["skill.test"].level, 1)
end)

t.test("displayed title shares caps with permanent perks and work speed", function()
	local c = {}
	local defs = {
		a = { kind = "workSpeed", add = 0.2, mult = 1.1 },
		b = { kind = "workSpeed", add = 0.1, mult = 1.2 },
		c = { kind = "yield", add = 0.5, mult = 2 },
	}
	for id in defs do
		rewards.grant(c, id, { perk = id })
	end
	c = reload(c)
	local add, mult = perks.combine(c, defs, "workSpeed", nil, nil, 10)
	t.eq(math.round(add * 100), 48)
	t.eq(mult, 1.2)
	local title = { kind = "workSpeed", add = 0.3, mult = 1.4 }
	add, mult = perks.combine(c, defs, "workSpeed", title)
	t.eq(add, 0.5)
	t.eq(mult, 1.25)
	t.eq(perks.workSpeed(1), 0)
	t.eq(perks.workSpeed(2), 0.02)
	t.eq(perks.workSpeed(11), 0.18)
end)
t.finish("rewards_spec")
