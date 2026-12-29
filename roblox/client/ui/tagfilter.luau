--!strict
-- Filter button and chip panel (B041). ctx.tags is the shared tag view module.

local nav = require("./nav")
local chips = require("./tagchips")

local filter = {}

function filter.state(ctx: any, key: string): { [string]: boolean }
	ctx.filters[key] = ctx.filters[key] or {}
	return ctx.filters[key]
end

local function count(sel: { [string]: boolean }): number
	local n = 0
	for _, on in sel do
		if on then
			n += 1
		end
	end
	return n
end

function filter.screen(ctx: any, key: string, entries: { any }, families: { string }): nav.Screen
	local sel = filter.state(ctx, key)
	local rows: { nav.Row } = {}
	local shown = #ctx.tags.filter(entries, sel)
	nav.button(rows, string.format("Done (%d of %d shown)", shown, #entries), function()
		nav.pop(ctx.nav)
	end)
	local list = ctx.tags.chips(entries, families)
	if #list == 0 then
		nav.text(rows, "Nothing to filter here.", "muted")
	end
	for _, id in list do
		nav.button(rows, (if sel[id] then "[x] " else "[ ] ") .. chips.full(ctx, id), function()
			if sel[id] then
				sel[id] = nil
			else
				sel[id] = true
			end
			ctx.nav.changed()
		end, if sel[id] then "on" else "chip")
	end
	if count(sel) > 0 then
		nav.button(rows, "Clear filters", function()
			table.clear(sel)
			ctx.nav.changed()
		end)
	end
	nav.text(rows, "Same family widens the list. Different families narrow it.", "muted")
	return { title = "Filter", rows = rows }
end

-- Adds the Filter button and returns the entries that pass.
function filter.apply(
	rows: { nav.Row },
	ctx: any,
	key: string,
	entries: { any },
	families: { string }
): { any }
	local sel = filter.state(ctx, key)
	local out = ctx.tags.filter(entries, sel)
	local n = count(sel)
	nav.button(
		rows,
		if n > 0 then string.format("Filter: %d on (%d of %d)", n, #out, #entries) else "Filter",
		function()
			nav.push(ctx.nav, "filter", function()
				return filter.screen(ctx, key, entries, families)
			end)
		end
	)
	if n > 0 and #out == 0 then
		nav.text(rows, "Nothing matches these filters.", "muted")
	end
	return out
end

return filter
