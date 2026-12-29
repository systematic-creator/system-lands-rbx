--!strict
-- Dialogue frame (B043). Text advances only when the player chooses.

local nav = require("./nav")

local dialogue = {}

function dialogue.screen(ctx: any): nav.Screen
	local d = ctx.sheets.dialogue
	local rows: { nav.Row } = {}
	nav.text(rows, d.text, "speech")
	for i, label in d.options do
		nav.button(rows, i .. ". " .. label, function()
			ctx.send({ type = "Talk", id = d.id, choice = i })
		end)
	end
	if not d.plain then
		nav.button(rows, "Inspect " .. d.name, function()
			ctx.request("inspect", d.id)
		end)
	end
	return { title = if d.level then d.name .. " (" .. d.level .. ")" else d.name, rows = rows }
end

return dialogue
