--!strict
local t = require("./harness")
local s = require("../../shared/system/skills")
local e = require("../../shared/system/evolve")
local serde = require("@lune/serde")
local a, b, k = "skill.aimed_shot", "skill.foragers_eye", "skill.keen_quarry"
local l, m, p = "skill.longshot", "skill.snap_shot", "skill.covering_shot"
local brace, deep = "skill.brace", "skill.brace_deep"
local defs = {
	[a] = {
		grade = "Minor",
		tags = { "disc.martial", "role.combat", "form.bow", "form.ranged", "dmg.pierce" },
	},
	[b] = {
		grade = "Minor",
		tags = { "role.noncombat", "role.gathering", "role.exploration", "form.observe" },
	},
	[k] = {
		grade = "Lesser",
		tags = { "disc.martial", "role.combat", "role.exploration", "form.bow", "form.observe", "dmg.pierce" },
	},
	[l] = { grade = "Lesser" },
	[m] = { grade = "Lesser" },
	[p] = {
		grade = "Lesser",
		tags = {
			"disc.martial",
			"role.combat",
			"role.support",
			"form.bow",
			"form.ranged",
			"form.control",
			"dmg.pierce",
		},
	},
	[brace] = { grade = "Lesser", tags = { "disc.martial", "role.defense" } },
	[deep] = { grade = "Greater" },
	["action.sneak"] = { tags = { "role.stealth", "role.noncombat", "form.track" } },
}
local function reload(c)
	return serde.decode("json", serde.encode("json", c))
end
t.test("missing skills, slots, combat and basic actions", function()
	local c = reload({ prof = {} })
	t.eq(s.used(c, defs), 0)
	t.eq(s.grant(c, defs, "action.sneak", false), false)
	t.eq(c.skills, nil)
	for _, id in { a, l, deep, b } do
		s.grant(c, defs, id, false)
	end
	t.eq(s.used(c, defs), 4)
	t.eq(c.skills[b].level, 1)
	t.eq(s.use(c, defs, b, true), false)
	t.eq(s.equip(c, defs, a, false, true), false)
	t.eq(s.equip(c, defs, a, false, false), true)
	t.eq(s.equip(c, defs, b, true, true), false)
	t.eq(s.equip(c, defs, b, true, false), true)
end)
t.test("successful practice, caps and selective scaling", function()
	for id, cap in { [a] = 10, [l] = 15, [deep] = 20 } do
		local c = { skills = { [id] = { level = 1 } } }
		s.equip(c, defs, id, true, false)
		s.use(c, defs, id, false)
		local row = c.skills[id]
		for level = 1, cap - 1 do
			for _ = 1, 5 * level - 1 do
				s.use(c, defs, id, true)
			end
			t.eq(row.level, level)
			s.use(c, defs, id, true)
			t.eq(row.level, level + 1)
		end
		s.use(c, defs, id, true)
		t.eq(row.practice, 0)
	end
	for _, field in { "damage", "absorption", "healing" } do
		t.eq(s.scale(3, field, 100), 104)
	end
	t.eq(s.scale(3, "hit", 10), 10)
	t.eq(s.scale(3, "passive", nil), nil)
end)
t.test("joint uses survive reload and confirmation consumes both", function()
	local c = { skills = { [a] = { level = 5, equipped = true }, [b] = { level = 4, equipped = true } } }
	for _ = 1, 9 do
		e.together(c)
	end
	c = reload(c)
	t.eq(e.mergePreview(c, defs), nil)
	e.together(c)
	t.eq(e.mergePreview(c, defs), nil)
	c.skills[b].level = 5
	local preview = e.mergePreview(c, defs)
	t.eq(preview.grade, "Lesser")
	t.eq(
		table.concat(preview.tags, ","),
		"disc.martial,dmg.pierce,form.bow,form.observe,role.combat,role.exploration"
	)
	t.eq(e.confirm(c, defs, a, k, true), false)
	t.eq(s.used(c, defs), 2)
	t.eq(e.confirm(c, defs, a, k, false), true)
	t.eq(s.used(c, defs), 1)
	t.eq(c.skills[k].level, 1)
	t.eq(c.skills[a], nil)
	t.eq(c.skills[b], nil)
end)
t.test("cap plus proof, ranked forms, one-step tags and reset", function()
	local c = { skills = { [a] = { level = 9, equipped = true } } }
	s.use(c, defs, a, true, { moving = true }, true)
	t.eq(#e.options(c, defs, a), 0)
	c.skills[a].level = 10
	c.skills[a].proof = nil
	t.eq(#e.options(c, defs, a), 0)
	s.use(c, defs, a, true, { distant = true, protecting = true }, true)
	s.use(c, defs, a, true, { protecting = true })
	c = reload(c)
	local options = e.options(c, defs, a)
	t.eq(#options, 3)
	t.eq(options[1].id, p)
	t.eq(
		table.concat(options[1].tags, ","),
		"disc.martial,dmg.pierce,form.bow,form.control,form.ranged,role.combat,role.support"
	)
	t.eq(table.concat(options[2].tags, ","), "disc.martial,dmg.pierce,form.bow,form.ranged,role.combat")
	t.eq(e.confirm(c, defs, a, l, true), false)
	t.eq(e.confirm(c, defs, a, l, false), true)
	c = reload(c)
	t.eq(table.concat(e.skillTags(defs, l), ","), table.concat(options[2].tags, ","))
	t.eq(c.skills[l].level, 1)
	t.eq(c.skills[a], nil)
end)
t.test("class deepening requires the reward", function()
	local c = { skills = { [brace] = { level = 1 } } }
	t.eq(#e.options(c, defs, brace), 0)
	t.eq(table.concat(e.options(c, defs, brace, true)[1].tags, ","), "disc.martial,role.defense")
	t.eq(e.confirm(c, defs, brace, deep, false, true), true)
	t.eq(s.used(c, defs), 0)
end)
t.finish("skills_spec")
