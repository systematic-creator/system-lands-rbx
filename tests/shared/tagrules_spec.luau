--!strict
local t = require("./harness")
local r = require("../../shared/system/tagrules")
local p = require("../../shared/system/paths")
local serde = require("@lune/serde")
local set = { ["role.gathering"] = true, ["role.support"] = true }
local match = { any = { "role.gathering", "role.support" } }
t.test("distinct learned rows, nested queries and alternatives", function()
	local row = { id = "a", level = 4, tags = set }
	local ctx =
		{ proficiencies = { row, row }, place = set, paths = { { id = "b", completed = true, tags = set } } }
	local rule = { from = "proficiencies", need = 2, match = match, at = 4 }
	t.eq(r.met(rule, ctx), false)
	rule.need = 1
	t.eq(
		r.met({
			all = {
				rule,
				{ from = "paths", match = match, at = "completed" },
				{
					any = {
						{ from = "self", match = match },
						{ from = "place", match = { oneOf = { match } } },
					},
				},
			},
		}, ctx),
		true
	)
	t.eq(r.met({ from = "place", match = { oneOf = { { oneOf = { match } } } } }, ctx), false)
end)
t.test("multiple subjects pay once, per-rule counters and throttle", function()
	local rule = { from = "actions", action = "pick", id = "a", match = match, need = 4 }
	local e = { action = "pick", target = "node", itemTags = set, targetTags = set, success = true, now = 0 }
	local defs = { x = { prerequisite = rule, sources = { rule, rule } } }
	local c = {}
	p.unlock(c, "x", "General")
	require("../../shared/system/slots").change(c.paths, "shared1", "x", 0)
	for i = 1, 4 do
		e.seq = i
		p.event(c, e, defs)
	end
	c = serde.decode("json", serde.encode("json", c))
	t.eq(c.paths.rows.x.steps, 3)
	t.eq(r.met(rule, c.paths), false)
	e.seq = 5
	e.now = 60
	p.event(c, e, defs)
	t.eq(r.met(rule, c.paths), true)
	rule.subject = "ability"
	t.eq(r.source(rule, e), false)
end)
t.finish("tagrules_spec")
