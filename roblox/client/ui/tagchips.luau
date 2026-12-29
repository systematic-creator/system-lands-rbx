--!strict
-- Labelled tag chips with descriptions (B041).

local nav = require("./nav")

local chips = {}
chips.UNKNOWN_HINT = "There is more to learn about this."

function chips.family(id: string): string
	return string.match(id, "^([^.]+)") or id
end

function chips.label(id: string): string
	local s = string.gsub(string.match(id, "%.(.+)$") or id, "_", " ")
	return string.upper(string.sub(s, 1, 1)) .. string.sub(s, 2)
end

function chips.compact(list: { string }?): string
	local out = {}
	for _, id in list or {} :: { string } do
		if id ~= "rarity.common" and #out < 3 then
			table.insert(out, "[" .. chips.label(id) .. "]")
		end
	end
	return table.concat(out, " ")
end

-- ctx.tag(id) -> { family, desc }
function chips.full(ctx: any, id: string): string
	local info = ctx.tag(id)
	local fam = if info then info.family else chips.family(id)
	if chips.family(id) == "rarity" then
		fam = "Item rarity"
	end
	return fam .. ": " .. chips.label(id)
end

function chips.describe(ctx: any, title: string, text: string)
	nav.push(ctx.nav, "chip", function()
		local rows: { nav.Row } = {}
		nav.text(rows, text)
		nav.button(rows, "Back", function()
			nav.pop(ctx.nav)
		end)
		return { title = title, rows = rows }
	end)
end

function chips.add(rows: { nav.Row }, ctx: any, list: { string }?, unknown: boolean?)
	if (not list or #list == 0) and not unknown then
		return
	end
	nav.text(rows, "Tags", "head")
	for _, id in list or {} :: { string } do
		local name = chips.full(ctx, id)
		nav.button(rows, "[" .. name .. "]", function()
			local info = ctx.tag(id)
			chips.describe(ctx, name, if info then info.desc else "No description.")
		end, "chip")
	end
	if unknown then
		nav.button(rows, "[? Unknown]", function()
			chips.describe(ctx, "Unknown", chips.UNKNOWN_HINT)
		end, "chip")
	end
end

return chips
