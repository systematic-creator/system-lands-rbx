--!strict
-- Notice meter state machine (B118, spec 3.22).

local tune = require("../../core/tune")
local tuning = require("../../data/tuning")

export type Meter = {
	value: number,
	state: string, -- Unaware | Suspicious | Investigating | Alerted | Searching | Calm
	quiet: number, -- seconds without evidence
	timer: number, -- seconds in the current state or phase
	looking: number?,
	x: number,
	z: number,
}

local notice = {}
local function n(k: string): number
	return tune.number(tuning, k)
end
local SUS, INV, ALERT = n("notice_suspicious"), n("notice_investigate"), n("notice_alert")
local SEARCH, CALM, SOUNDCAP = n("notice_search"), n("notice_calm"), n("notice_sound_cap")
local DECAY = n("notice_decay")

notice.GAIT = { still = 0.5, sneak = 0.6, walk = 1, sprint = 1.5 } :: { [string]: number }
notice.MAX_TARGETS = 4

function notice.new(): Meter
	return { value = 0, state = "Unaware", quiet = 0, timer = 0, x = 0, z = 0 }
end

function notice.concealment(kAgi: number, kDex: number, stealth: number?, gait: string): number
	if gait ~= "sneak" and gait ~= "still" then
		return 0
	end
	return 0.7 * kAgi + 0.3 * kDex + math.max(1, stealth or 1) - 1
end

function notice.skill(awareness: number, concealment: number): number
	return math.clamp(1 + 0.03 * (awareness - concealment), 0.7, 1.3)
end

function notice.fillRate(d: number, range: number, gait: string, skill: number): number
	return (20 + 60 * (1 - math.clamp(d / range, 0, 1))) * notice.GAIT[gait] * skill
end

function notice.alert(m: Meter): boolean
	return m.state == "Alerted" or m.state == "Searching"
end

local function enter(m: Meter, state: string)
	m.state = state
	m.timer = 0
	m.looking = nil
end

function notice.attacked(m: Meter, x: number, z: number)
	m.value, m.quiet, m.x, m.z = ALERT, 0, x, z
	if m.state ~= "Alerted" then
		enter(m, "Alerted")
	end
end

-- Raises the meter to at least `value` and starts an investigation (distraction, waking).
function notice.investigate(m: Meter, value: number, x: number, z: number): boolean
	if notice.alert(m) then
		return false
	end
	m.value, m.quiet, m.x, m.z = math.max(m.value, value), 0, x, z
	enter(m, "Investigating")
	return true
end

-- An ally's call: search from `value`.
function notice.search(m: Meter, value: number, x: number, z: number): boolean
	if notice.alert(m) then
		return false
	end
	m.value, m.quiet, m.x, m.z = value, 0, x, z
	enter(m, "Searching")
	return true
end

function notice.calm(m: Meter)
	m.value = CALM
	enter(m, "Calm")
end

-- Called when an investigator reaches the last known position.
function notice.arrived(m: Meter)
	if m.state == "Investigating" and not m.looking then
		m.looking = 0
	end
end

-- Advances one tick. `seen` and `heard` are fill per second. Returns the new state if it changed.
function notice.step(
	m: Meter,
	dt: number,
	seen: number,
	heard: number,
	x: number?,
	z: number?,
	tooFar: boolean?
): string?
	local before = m.state
	m.timer += dt
	local evidence = seen > 0 or heard > 0
	if evidence then
		m.quiet = 0
		if x and z then
			m.x, m.z = x, z
		end
		local gain = math.max(seen, heard) * dt
		if seen <= 0 then
			gain = math.max(0, math.min(gain, SOUNDCAP - m.value))
		end
		m.value = math.min(ALERT, m.value + gain)
	else
		m.quiet += dt
	end

	local s = m.state
	if s == "Alerted" then
		if tooFar then
			notice.calm(m)
		elseif m.quiet >= n("notice_lose") - 1e-6 then
			m.value = SEARCH
			enter(m, "Searching")
		else
			m.value = ALERT
		end
	elseif m.value >= ALERT - 1e-6 then
		m.value = ALERT
		enter(m, "Alerted")
	elseif s == "Searching" then
		if tooFar or m.timer >= n("notice_search_time") - 1e-6 then
			notice.calm(m)
		end
	elseif s == "Investigating" then
		m.value = math.max(m.value, INV)
		if m.looking then
			m.looking += dt
		end
		local done = if m.looking
			then m.looking >= n("notice_look") - 1e-6
			else m.timer >= n("notice_giveup") - 1e-6
		if tooFar or done then
			notice.calm(m)
		end
	elseif m.value >= INV then
		enter(m, "Investigating")
	elseif s == "Calm" then
		if not evidence then
			m.value = math.max(0, m.value - DECAY * dt)
			if m.value <= 1e-6 then
				m.value = 0
				enter(m, "Unaware")
			end
		end
	else
		if m.quiet > n("notice_decay_delay") then
			m.value = math.max(0, m.value - DECAY * dt)
		end
		if s == "Unaware" and m.value >= SUS then
			enter(m, "Suspicious")
		elseif s == "Suspicious" and m.value <= 0 then
			enter(m, "Unaware")
		end
	end
	return if m.state ~= before then m.state else nil
end

return notice
