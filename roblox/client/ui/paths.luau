--!strict
-- Paths and Journal tabs (B044).

local nav = require("./nav")
local chips = require("./tagchips")
local filter = require("./tagfilter")

local paths = {}

paths.FAMILIES = { "disc", "role", "form" }
local ROMAN = { "I", "II", "III", "IV", "V" }

local function progress(p: any): string
	return string.format("Tier %s  %d/%d %s", ROMAN[p.tier] or tostring(p.tier), p.steps, p.need, p.unit)
end

function paths.shared(ctx: any, list: { any }, p: any): { string }
	for _, c in list do
		if c.slot == "Class" and c ~= p then
			return ctx.tags.shared(p.tags, c.score or c.tags)
		end
	end
	return {}
end

function paths.detail(ctx: any, list: { any }, p: any): nav.Screen
	local rows: { nav.Row } = {}
	nav.text(
		rows,
		p.kind .. " Path" .. (if p.slot then ", " .. p.slot .. " slot" else ", not equipped"),
		"head"
	)
	nav.bar(rows, progress(p), p.steps, p.need)
	nav.text(rows, "Progress from: " .. p.source)
	if #p.rewards > 0 then
		nav.list(rows, "Rewards", p.rewards)
	end
	local shared = paths.shared(ctx, list, p)
	if #shared > 0 then
		nav.text(rows, "Shared with your Class: " .. chips.compact(shared), "head")
	end
	chips.add(rows, ctx, p.tags)
	return { title = p.name, rows = rows }
end

function paths.rows(rows: { nav.Row }, ctx: any)
	local s = ctx.sheets.paths
	if not s then
		nav.text(rows, "Loading...", "muted")
		return
	end
	ctx.memberSwitch(rows, "paths", s)
	local used = 0
	for _, p in s.paths do
		if p.slot == "Shared" then
			used += 1
		end
	end
	nav.text(
		rows,
		string.format("Shared slots %d/%d%s", used, s.slots, if s.sample then "   (sample Paths)" else "")
	)
	local shown = filter.apply(rows, ctx, "paths", s.paths, paths.FAMILIES)
	for _, group in { "Equipped", "Available" } do
		local first = true
		for _, p in shown do
			if (p.slot ~= nil) == (group == "Equipped") then
				if first then
					nav.text(rows, group, "head")
					first = false
				end
				local link = if #paths.shared(ctx, s.paths, p) > 0 then "  +Class" else ""
				table.insert(rows, {
					text = string.format("%s  %s%s", p.name, progress(p), link),
					fill = math.clamp(p.steps / math.max(p.need, 1), 0, 1),
					act = function()
						nav.push(ctx.nav, "path", function()
							return paths.detail(ctx, s.paths, p)
						end)
					end,
				})
			end
		end
	end
end

function paths.journal(rows: { nav.Row }, ctx: any, e: nav.Entry)
	local s = ctx.sheets.journal
	if not s then
		nav.text(rows, "Loading...", "muted")
		return
	end
	local people = e.state.people == true
	nav.button(rows, if people then "Show quests" else "Show people", function()
		e.state.people = not people
		ctx.nav.changed()
	end)
	if people then
		if #s.people == 0 then
			nav.text(rows, "You haven't met anyone yet.", "muted")
			return
		end
		for _, p in filter.apply(rows, ctx, "people", s.people, { "role", "form", "civic" }) do
			nav.button(rows, string.format("%s, %s (%s)", p.name, p.job, p.level), function()
				ctx.request("inspect", p.id)
			end)
		end
		return
	end
	if s.sample then
		nav.text(rows, "Sample quests", "muted")
	end
	for _, q in filter.apply(rows, ctx, "journal", s.quests, { "errand", "role" }) do
		nav.text(rows, string.format("%s%s (%s)", if q.tracked then "* " else "", q.name, q.state), "head")
		nav.text(rows, q.goal .. "  " .. chips.compact(q.tags))
	end
end

return paths
