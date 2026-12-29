--!strict
-- Compact creature card (B132, spec 4.4): the PERCEPTION band word with its stat value.

local nav = require("./nav")
local chips = require("./tagchips")

local card = {}

function card.perception(s: any): string
	local line = string.format("Perception: %s (%d)", s.perception, s.per)
	return if s.sight then line .. string.format(", sees %.1f tiles by day", s.sight) else line
end

function card.screen(ctx: any, s: any): nav.Screen
	local rows: { nav.Row } = {}
	nav.text(rows, string.format("%s, %s, %s", s.role, s.state, s.condition))
	nav.text(rows, "Behavior: " .. s.behavior)
	nav.text(rows, card.perception(s))
	if s.food then
		nav.text(rows, "Food: " .. s.food)
	end
	if not s.tameable then
		nav.text(rows, "Cannot be tamed", "muted")
	end
	chips.add(rows, ctx, s.tags, s.unknown)
	return { title = s.name, rows = rows }
end

return card
