--!strict
-- Map tab (B043). Only discovered cells are drawn.

local nav = require("./nav")
local filter = require("./tagfilter")

local map = {}

map.STATES = { "Rumored", "Seen from afar", "Explored" }

function map.rows(rows: { nav.Row }, ctx: any): any
	local s = ctx.sheets.map
	if not s then
		nav.text(rows, "Loading...", "muted")
		return nil
	end
	local shown = filter.apply(rows, ctx, "map", s.cells, { "biome" })
	local counts: { [string]: number } = {}
	local names = {}
	local here = "Unknown"
	for _, c in s.cells do
		if c.cx == s.cx and c.cz == s.cz then
			here = c.name
		end
	end
	for _, c in shown do
		local k = c.name .. ", " .. (map.STATES[c.state] or "?")
		if not counts[k] then
			table.insert(names, k)
		end
		counts[k] = (counts[k] or 0) + 1
	end
	table.sort(names)
	nav.text(rows, string.format("@ You are in %s [%d_%d]", here, s.cx, s.cz), "head")
	for _, k in names do
		nav.text(rows, string.format("%s: %d", k, counts[k]))
	end
	return { width = s.width, height = s.height, cells = shown, cx = s.cx, cz = s.cz }
end

return map
