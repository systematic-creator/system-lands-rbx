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
	nav.button(rows, "Inspect " .. d.name, function()
		ctx.request("inspect", d.id)
	end)
	return { title = d.name .. " (" .. d.level .. ")", rows = rows }
end

return dialogue
