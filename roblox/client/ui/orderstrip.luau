--!strict
-- Order strip: the selected member's queued orders (B042).

local strip = {}

function strip.text(snap: any, selected: string, view: string): string?
	if view ~= "top" then
		return nil
	end
	local parts = {}
	for _, m in snap.members do
		if (m.id == selected or selected == "all") and #m.orders > 0 then
			local list = {}
			for i, o in m.orders do
				list[i] = i .. " " .. o.kind
			end
			table.insert(parts, m.name .. ": " .. table.concat(list, " > "))
		end
	end
	if #parts == 0 then
		return if snap.speed == 0 then "Planning: choose a spot or a target to queue an order" else nil
	end
	return (if snap.speed == 0 then "Plan  " else "") .. table.concat(parts, "   ")
end

return strip
