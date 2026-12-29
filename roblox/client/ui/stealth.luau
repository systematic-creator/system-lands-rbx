--!strict
-- Stealth display rules (B119): notice icons, exposure and which cones to draw.

local stealth = {}

-- Each state has its own mark and a written name, so colour is never needed.
stealth.STATES = {
	Unaware = { icon = "o", name = "Unaware" },
	Suspicious = { icon = "(-)", name = "Suspicious" },
	Investigating = { icon = "<>?", name = "Investigating" },
	Alerted = { icon = "(O)!", name = "Alerted" },
	Searching = { icon = "Q", name = "Searching" },
	Calm = { icon = "v", name = "Calm-down" },
} :: { [string]: { icon: string, name: string } }

stealth.MODES = { "Automatic", "Selected", "Off" }

function stealth.meter(state: string, value: number): string
	local s = stealth.STATES[state]
	if not s then
		return ""
	end
	if state == "Unaware" then
		return if value >= 1 then "o ..." else ""
	elseif state == "Alerted" then
		return s.icon .. " " .. s.name
	end
	local filled = math.clamp(math.floor(value / 20 + 0.5), 0, 5)
	return string.format("%s %s %s", s.icon, s.name, string.rep("|", filled) .. string.rep(".", 5 - filled))
end

function stealth.label(sv: any, who: string): string?
	if not sv then
		return nil
	end
	local sneaking = sv.sneaking[who] == true
	if not sneaking and sv.exposure == "Hidden" then
		return nil
	end
	local mark = if sv.exposure == "Detected" then "! " elseif sv.exposure == "Being noticed" then "? " else ""
	if sneaking then
		return string.format("Sneaking: %s%s (%s)", mark, sv.exposure, sv.light)
	end
	return mark .. sv.exposure
end

function stealth.limit(view: string, console: boolean, sneaking: boolean, mode: string): number
	if mode == "Off" then
		return 0
	elseif mode == "Selected" then
		return 1
	elseif view == "top" then
		return if console then 6 else 4
	elseif not sneaking then
		return 0
	end
	return if view == "first" then 1 else 2
end

-- The server sends cones in priority order. A selected watcher goes first.
function stealth.pick(cones: { any }, limit: number, selected: string?, mode: string): { any }
	local out = {}
	for _, c in cones do
		if c.id == selected and limit > 0 then
			table.insert(out, c)
		end
	end
	if mode ~= "Selected" then
		for _, c in cones do
			if c.id ~= selected and #out < limit then
				table.insert(out, c)
			end
		end
	end
	return out
end

return stealth
