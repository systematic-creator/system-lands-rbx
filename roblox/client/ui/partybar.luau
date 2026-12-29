--!strict
-- Party bar text (B042).

local partybar = {}

-- Returns the portrait text and the health fraction.
function partybar.entry(m: any, hp: any?, selected: boolean, sneaking: boolean?): (string, number?)
	local text = (if selected then "> " else "") .. m.name
	if #m.orders > 0 then
		text ..= string.format(" (%d/4)", #m.orders)
	elseif m.holding then
		text ..= " (hold)"
	end
	if not hp then
		return text, nil
	end
	if hp.state == "down" then
		return text .. "\nDOWN", 0
	end
	text ..= string.format("\n%d/%d", hp.hp, hp.max)
	if hp.wounded then
		text ..= " hurt"
	end
	if sneaking then
		text ..= " sneak"
	end
	return text, math.clamp(hp.hp / math.max(hp.max, 1), 0, 1)
end

return partybar
