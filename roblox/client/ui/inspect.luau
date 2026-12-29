--!strict
-- Inspect panel for people, creatures and things (B039, B136).

local nav = require("./nav")
local chips = require("./tagchips")
local status = require("./status")

local inspect = {}

inspect.TABS = { "Overview", "Paths", "Abilities", "Life", "Join" }

local function locked(rows: { nav.Row }, level: string)
	nav.text(rows, "Not known yet. Reach " .. level .. " to learn more.", "muted")
end

function inspect.screen(ctx: any, s: any, tab: number): nav.Screen
	local rows: { nav.Row } = {}
	if s.kind == "creature" then
		nav.text(rows, string.format("%s, %s, %s", s.role, s.state, s.condition))
		nav.text(rows, "Behavior: " .. s.behavior)
		nav.text(rows, string.format("Perception: %s (%d)", s.perception, s.per))
		if s.food then
			nav.text(rows, "Food: " .. s.food)
		end
		if not s.tameable then
			nav.text(rows, "Cannot be tamed", "muted")
		end
		chips.add(rows, ctx, s.tags, s.unknown)
		return { title = s.name, rows = rows }
	elseif s.kind == "thing" then
		nav.text(rows, string.format("%d left to gather", s.left))
		chips.add(rows, ctx, s.tags, s.unknown)
		return { title = s.name, rows = rows }
	end
	if tab == 1 then
		nav.text(rows, "Familiarity: " .. s.level .. (if s.hostile then " (hostile)" else ""), "head")
		nav.text(rows, string.format("%s. %s.", s.job, s.condition))
		nav.text(rows, "Gear: " .. s.gear)
		if s.home then
			nav.text(rows, "Home: " .. s.home)
			nav.text(rows, "Personality: " .. s.personality)
		end
		chips.add(rows, ctx, s.tags, s.unknown)
	elseif tab == 2 then
		nav.list(rows, "Paths", s.paths)
		if s.history then
			nav.list(rows, "History", s.history)
		elseif s.level ~= "Trusted" then
			locked(rows, "Familiar")
		end
	elseif tab == 3 then
		if s.stats then
			nav.text(rows, "Stats", "head")
			status.statRows(rows, s.stats)
			nav.list(rows, "Skills", s.skills)
		else
			locked(rows, "Trusted")
		end
		nav.list(rows, "Proficiencies", s.profs)
	elseif tab == 4 then
		if s.family then
			nav.text(rows, "Family: " .. s.family)
		end
		nav.list(rows, "Traits", s.traits)
		if s.concerns then
			nav.text(rows, "Concerns: " .. s.concerns)
		end
		nav.list(rows, "Ties", s.ties)
		if #rows == 0 then
			if s.level == "Trusted" then
				nav.text(rows, "Nothing recorded yet.", "muted")
			else
				locked(rows, "Met")
			end
		end
	elseif s.join then
		nav.text(rows, s.join)
	elseif s.level == "Trusted" then
		nav.text(rows, "Already in your party.")
	else
		locked(rows, "Familiar")
	end
	return { title = s.name, rows = rows, tabs = inspect.TABS, tab = tab }
end

function inspect.picker(ctx: any, list: { any }): nav.Screen
	local rows: { nav.Row } = {}
	if #list == 0 then
		nav.text(rows, "Nothing nearby to inspect.", "muted")
	end
	for _, t in list do
		nav.button(rows, if t.d > 0 then string.format("%s (%d tiles)", t.name, t.d) else t.name, function()
			ctx.request("inspect", t.id)
		end)
	end
	return { title = "Inspect", rows = rows }
end

return inspect
