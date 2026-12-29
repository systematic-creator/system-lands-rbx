--!strict
-- Ambush planner (B124, spec 3.22).

local nav = require("./nav")

local ambush = {}
local KIND: { [string]: string } = { Attack = "Attack", KnockOut = "Knock out" }

function ambush.describe(r: any): string
	return string.format(
		"%d tiles away, reach %.1f. %s. %s",
		r.d,
		r.range,
		if r.los then "Clear line" else "Line blocked",
		if r.kind == "KnockOut"
			then "Knocks out"
			elseif r.bonus > 0 then "+" .. r.bonus .. "% opener"
			else "No opener bonus"
	)
end

function ambush.targets(ctx: any, member: string): nav.Screen
	local s = ctx.sheets.ambush
	local rows: { nav.Row } = {}
	for _, t in s.targets do
		nav.text(rows, string.format("%s, %d tiles (%s)", t.name, t.d, t.state), "head")
		for _, kind in { "Attack", "KnockOut" } do
			if kind == "Attack" or t.ko then
				nav.button(rows, KIND[kind] .. " " .. t.name, function()
					ctx.send({ type = "Ambush", op = "assign", member = member, target = t.id, kind = kind })
					nav.pop(ctx.nav)
				end)
			end
		end
	end
	if #s.targets == 0 then
		nav.text(rows, "No known targets nearby.", "muted")
	end
	return { title = "Choose a target", rows = rows }
end

function ambush.screen(ctx: any): nav.Screen
	local s = ctx.sheets.ambush
	local rows: { nav.Row } = {}
	if s.count > 0 and not s.live then
		nav.button(rows, "Set ambush", function()
			ctx.send({ type = "Ambush", op = "launch" })
		end)
	end
	nav.button(
		rows,
		"Trigger: " .. (if s.mode == "signal" then "On my signal" else "All in position"),
		function()
			ctx.send({ type = "Ambush", op = "mode", kind = if s.mode == "signal" then "ready" else "signal" })
		end
	)
	for _, r in s.rows do
		nav.button(
			rows,
			r.name .. ": " .. (if r.kind then KIND[r.kind] .. " " .. r.tname else "choose a target"),
			function()
				nav.push(ctx.nav, "ambushTarget", function()
					return ambush.targets(ctx, r.id)
				end)
			end
		)
		if r.kind then
			nav.text(rows, ambush.describe(r), "muted")
			nav.button(rows, "Remove " .. r.name, function()
				ctx.send({ type = "Ambush", op = "remove", member = r.id })
			end)
		end
	end
	if s.count > 0 then
		nav.button(rows, "Cancel ambush", function()
			ctx.send({ type = "Ambush", op = "cancel" })
		end)
	end
	nav.text(rows, "Members sneak into place. Moving yourself cancels the plan.", "muted")
	return { title = "Ambush", rows = rows }
end

return ambush
