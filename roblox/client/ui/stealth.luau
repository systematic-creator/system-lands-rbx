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

local ACTS: { [string]: string } = {
	knockout = "Knocking out",
	pickup = "Picking up",
	setdown = "Setting down",
	distract = "Tossing",
	wake = "Waking ally",
}

-- Overhead text for stealth states (B134).
function stealth.state(f: any): string?
	if f.state == "ko" then
		return string.format("zz Knocked out %ds", f.ko or 0)
	elseif f.spared then
		return "Spared"
	elseif f.act and ACTS[f.act] then
		return string.format("%s %d%%", ACTS[f.act], math.floor((f.prog or 0) * 100))
	elseif f.call then
		return "(( Calling for help ))"
	end
	return nil
end

local BUTTONS: { [string]: string } =
	{ KnockOut = "Knock out", PickUp = "Pick up", SetDown = "Set down", Spared = "Talk" }
function stealth.button(sv: any): string
	return (sv and sv.act and BUTTONS[sv.act]) or "Interact"
end

-- Entries for the Orders menu.
function stealth.orders(sv: any, who: string): { any }
	local list = {}
	if not sv then
		return list
	end
	local function add(label: string, action: string, arg: string?)
		table.insert(list, { label = label, action = action, arg = arg })
	end
	if sv.plan and sv.plan.live then
		if sv.plan.mode == "signal" then
			add("Start ambush", "ambushOp", "signal")
		end
		add("Cancel ambush", "ambushOp", "cancel")
	end
	if sv.carry and sv.carry[who] then
		add("Set down", "stealthAct", "SetDown")
		return list
	end
	if sv.canKo then
		add("Knock out", "stealthAct", "KnockOut")
	end
	if sv.canLift then
		add("Pick up", "stealthAct", "PickUp")
	end
	if sv.foes then
		add(if sv.distract then "Distract (" .. sv.distract .. "s)" else "Distract", "stealthAct", "Distract")
		if not (sv.plan and sv.plan.live) then
			add("Ambush", "ambush")
		end
	end
	return list
end

function stealth.label(sv: any, who: string): string?
	if not sv then
		return nil
	end
	local held = sv.carry and sv.carry[who]
	if held then
		return string.format("Carrying %s (%ds left)", held.name, held.left)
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

function stealth.plan(sv: any): string?
	local p = sv and sv.plan
	if not p or #p.lines == 0 then
		return nil
	end
	if not p.live then
		return string.format("Ambush plan: %d assigned", #p.lines)
	end
	return string.format(
		"Ambush: %d/%d in position%s",
		p.ready,
		#p.lines,
		if p.mode == "signal" then ", waiting for your signal" else ""
	)
end

return stealth
