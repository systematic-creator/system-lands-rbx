--!strict
-- Order strip: the selected member's queued orders (B042).

local stealth = require("./stealth")
local strip = {}
local NAMES: { [string]: string } = { KnockOut = "Knock out", PickUp = "Pick up", SetDown = "Set down" }

function strip.text(snap: any, selected: string, view: string): string?
	local plan = stealth.plan(snap.stealth)
	if view ~= "top" then
		return plan
	end
	local parts = {}
	for _, m in snap.members do
		if (m.id == selected or selected == "all") and #m.orders > 0 then
			local list = {}
			for i, o in m.orders do
				list[i] = i .. " " .. (NAMES[o.kind] or o.kind)
			end
			table.insert(parts, m.name .. ": " .. table.concat(list, " > "))
		end
	end
	if plan then
		table.insert(parts, 1, plan)
	end
	if #parts == 0 then
		return if snap.speed == 0 then "Planning: choose a spot or a target to queue an order" else nil
	end
	return (if snap.speed == 0 then "Plan  " else "") .. table.concat(parts, "   ")
end

return strip
