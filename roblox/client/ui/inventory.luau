--!strict
-- Inventory tab (B040).

local nav = require("./nav")
local chips = require("./tagchips")
local filter = require("./tagfilter")
local transfer = require("./transfer")

local inventory = {}

inventory.FAMILIES = { "use", "mat", "trait" }

function inventory.rows(rows: { nav.Row }, ctx: any, e: nav.Entry)
	local g = ctx.goods
	if not g or #g.members == 0 then
		nav.text(rows, "Loading...", "muted")
		return
	end
	local i = math.clamp(e.state.who or 1, 1, #g.members)
	local m = g.members[i]
	if #g.members > 1 then
		nav.button(rows, m.name .. "'s pack (switch)", function()
			e.state.who = i % #g.members + 1
			ctx.nav.changed()
		end)
	end
	nav.bar(rows, string.format("Carry %.1f / %d (%s)", m.weight, m.capacity, m.load), m.weight, m.capacity)
	nav.text(rows, string.format("%d tallies", m.tallies))
	local shown = filter.apply(rows, ctx, "inventory", m.items, inventory.FAMILIES)
	if #m.items == 0 then
		nav.text(rows, "This pack is empty.", "muted")
	end
	for _, item in shown do
		nav.button(
			rows,
			string.format("%s x%d  %s", item.name, item.qty, chips.compact(item.tags)),
			function()
				nav.push(ctx.nav, "transfer", function()
					return transfer.screen(ctx, m, item)
				end)
			end
		)
	end
	if ctx.dev then
		nav.button(rows, "Test: add wood + mana-dense wood", function()
			ctx.send({ type = "TestGrant" })
		end)
	end
end

return inventory
