--!strict
-- Status tab: Stats and Growth (B039, B136).

local nav = require("./nav")

local status = {}

function status.statRows(rows: { nav.Row }, list: { any })
	for _, s in list do
		nav.text(rows, string.format("%s: %d", s.name, s.value))
	end
end

function status.rows(rows: { nav.Row }, ctx: any, e: nav.Entry)
	local s = ctx.sheets.status
	if not s then
		nav.text(rows, "Loading...", "muted")
		return
	end
	ctx.memberSwitch(rows, "status", s)
	nav.bar(rows, string.format("Health %d / %d", s.hp, s.max), s.hp, s.max)
	nav.text(rows, string.format("Fatigue %d   Armor %d   Behavior: %s", s.fatigue, s.armor, s.stance))
	nav.text(rows, string.format("%d tallies%s", s.tallies, if s.wounded then "   Wounded" else ""))
	local growth = e.state.growth == true
	nav.button(rows, if growth then "Show stats" else "Show growth", function()
		e.state.growth = not growth
		ctx.nav.changed()
	end)
	if growth then
		nav.text(rows, if s.sample then "Proficiencies (sample)" else "Proficiencies", "head")
		if #s.growth == 0 then
			nav.text(rows, "None learned yet.", "muted")
		end
		for _, g in s.growth do
			nav.bar(
				rows,
				string.format("%s %d (%s)  %d/%d", g.name, g.level, g.rank, g.have, g.need),
				g.have,
				g.need
			)
		end
	else
		nav.text(rows, "Stats", "head")
		if s.usp and s.usp > 0 then
			nav.text(rows, string.format("%d unspent points saved for later", s.usp), "muted")
		end
		status.statRows(rows, s.stats)
	end
end

return status
