--!strict
-- Companion behavior setup (B139, B140, spec 3.18 and 3.23). Lists only: tap, or D-pad and A.

local nav = require("./nav")

local behavior = {}

function behavior.screen(ctx: any, e: nav.Entry, d: any): nav.Screen
	local s = ctx.sheets.behavior
	local rows: { nav.Row } = {}
	local function send(op: string, value: string?, slot: number?)
		ctx.send({ type = "Behavior", member = s.id, op = op, value = value, slot = slot })
	end
	ctx.memberSwitch(rows, "behavior", s)
	if e.tab == 1 then
		nav.text(rows, "Used when you aren't controlling " .. s.name .. ".", "muted")
		for _, p in d.presets do
			nav.button(rows, (if p.id == s.preset then "[x] " else "[ ] ") .. p.id, function()
				send("preset", p.id)
			end)
		end
		nav.text(rows, d.preset[s.preset].text)
		nav.text(rows, "Priority rules", "head")
		for i = 1, d.MAX_RULES do
			local r = d.rule[s.rules[i]]
			nav.button(rows, string.format("Rule %d: %s", i, if r then r.text else "None"), function()
				nav.push(ctx.nav, "behaviorRule", function()
					local list: { nav.Row } = {}
					local function pick(label: string, id: string?)
						nav.button(list, label, function()
							send("rule", id, i)
							nav.pop(ctx.nav)
						end)
					end
					for _, x in d.rules do
						if not table.find(s.rules, x.id) then
							pick(x.text, x.id)
						end
					end
					pick("None", nil)
					nav.text(list, "Healing uses a bandage this member carries.", "muted")
					return { title = "Rule " .. i, rows = list }
				end)
			end)
		end
	else
		if not s.live then
			nav.text(rows, "Saved now. Companions start doing this work in a later version.", "muted")
		end
		nav.button(rows, "Settlement work: " .. (if s.on then "On" else "Off"), function()
			send("on")
		end)
		nav.text(rows, "Work priority (1 is first)", "head")
		for _, j in d.jobs do
			local r = s.work[j.id]
			nav.button(rows, j.name .. ": " .. (if r then tostring(r) else "Off"), function()
				send("work", j.id)
			end)
		end
		nav.text(rows, "Day schedule", "head")
		for b = 1, 6 do
			local h = (b - 1) * 4
			local part = string.sub(s.day, h + 1, h + 4)
			local names = {}
			for i = 1, 4 do
				local n = d.slots[string.sub(part, i, i)]
				if names[#names] ~= n then
					table.insert(names, n)
				end
			end
			nav.button(
				rows,
				string.format("%02d:00-%02d:00  %s", h, h + 4, table.concat(names, "/")),
				function()
					send("block", nil, b)
				end
			)
		end
		for _, x in d.schedules do
			nav.button(rows, "Use: " .. x.name, function()
				send("schedule", x.id)
			end)
		end
	end
	return { title = "Companion behavior", rows = rows, tabs = { "Field", "Settlement" }, tab = e.tab }
end

return behavior
