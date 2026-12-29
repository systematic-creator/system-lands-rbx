--!strict
-- Transfer panel and two-sided trade (B040).

local nav = require("./nav")
local chips = require("./tagchips")

local transfer = {}

function transfer.amounts(qty: number): { number }
	local out = { 1 }
	if qty > 5 then
		table.insert(out, 5)
	end
	if qty > 1 then
		table.insert(out, math.min(qty, 50))
	end
	return out
end

function transfer.screen(ctx: any, from: any, item: any): nav.Screen
	local rows: { nav.Row } = {}
	nav.text(
		rows,
		string.format(
			"%s has %d. Weight %.2f each, value %s.",
			from.name,
			item.qty,
			item.weight or 0,
			tostring(item.value or 0)
		)
	)
	local others = 0
	for _, to in ctx.goods.members do
		if to.id ~= from.id then
			others += 1
			for _, n in transfer.amounts(item.qty) do
				nav.button(rows, string.format("Give %d to %s", n, to.name), function()
					ctx.send({ type = "GiveItem", from = from.id, to = to.id, index = item.index, qty = n })
					nav.pop(ctx.nav)
				end)
			end
		end
	end
	if others == 0 then
		nav.text(rows, "Nobody else in the party.", "muted")
	end
	chips.add(rows, ctx, item.tags)
	return { title = item.name, rows = rows }
end

function transfer.price(side: string, unit: number, qty: number): number
	return if side == "buy" then math.ceil(unit * qty * 1.2 - 1e-9) else math.floor(unit * qty * 0.7 + 1e-9)
end

function transfer.trade(ctx: any, tab: number): nav.Screen
	local t = ctx.sheets.trade
	local rows: { nav.Row } = {}
	local side = if tab == 1 then "buy" else "sell"
	nav.text(rows, string.format("You: %d tallies   Trader: %d tallies", t.tallies, t.cash), "head")
	local list = t[side]
	if #list == 0 then
		nav.text(rows, "Nothing here.", "muted")
	end
	for _, item in list do
		nav.button(rows, string.format("%s x%d   %d each", item.name, item.qty, item.price), function()
			nav.push(ctx.nav, "deal", function()
				local r: { nav.Row } = {}
				for _, n in transfer.amounts(item.qty) do
					local verb = if side == "buy" then "Buy" else "Sell"
					nav.button(
						r,
						string.format("%s %d for %d tallies", verb, n, transfer.price(side, item.unit, n)),
						function()
							ctx.send({ type = "Trade", side = side, index = item.index, qty = n })
							nav.pop(ctx.nav)
						end
					)
				end
				chips.add(r, ctx, item.tags)
				return { title = item.name, rows = r }
			end)
		end)
	end
	return {
		title = "Trade with " .. t.name .. (if t.sample then " (sample)" else ""),
		rows = rows,
		tabs = { "Buy", "Sell" },
		tab = tab,
	}
end

return transfer
