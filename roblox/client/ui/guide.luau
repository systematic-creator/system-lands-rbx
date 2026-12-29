--!strict
-- Field Guide and guidance choices (B074, spec 3.7).

local nav = require("./nav")

local guide = {}

function guide.rows(rows: { nav.Row }, ctx: any)
	local s = ctx.sheets.guide
	if not s then
		nav.text(rows, "Loading...", "muted")
		return
	end
	if s.live then
		nav.button(rows, "Guidance: " .. (if s.on then "On" else "Off"), function()
			ctx.send({ type = "Guide", op = if s.on then "skip" else "resume" })
		end)
		nav.text(rows, "Turning guidance off hides tips only. Your goal and its direction stay.", "muted")
		nav.button(rows, "Pause when a fight starts: " .. (if s.auto then "On" else "Off"), function()
			ctx.send({ type = "Guide", op = if s.auto then "never" else "accept" })
		end)
	end
	for _, g in s.entries do
		nav.text(rows, g.title .. (if g.learned then " (learned)" else ""), "head")
		nav.text(rows, g.text)
	end
end

-- Entries for the top of the Orders menu.
function guide.orders(story: any): { any }
	if not story then
		return {}
	elseif story.offer == "autopause" then
		return {
			{ label = "Auto-pause: accept", action = "guide", arg = "accept" },
			{ label = "Auto-pause: not now", action = "guide", arg = "decline" },
			{ label = "Auto-pause: never ask", action = "guide", arg = "never" },
		}
	elseif story.guide and story.tip then
		return { { label = "Skip guidance", action = "guide", arg = "skip" } }
	end
	return {}
end

-- Text for the prompt strip.
function guide.tip(story: any, pad: boolean): string?
	if not story then
		return nil
	end
	local t = story.tip and ((if pad then story.pad else story.touch) or story.tip)
	if story.offer == "autopause" then
		local o = "Pause when fights start? Answer in Orders" .. (if pad then " (pause, then X)." else ".")
		return if t then t .. "\n" .. o else o
	end
	return t or nil
end

return guide
