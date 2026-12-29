--!strict
-- Combat statuses (B031, spec 3.10): no stacking, at most 3, cleared at combat end or downing.

local tune = require("../../core/tune")
local tuning = require("../../data/tuning")

export type Def = { chance: number, duration: number, tags: { string } }
export type Set = { active: { [string]: number }, immune: number, tick: number }

local status = {}

status.DEFS = {
	["status.cut"] = { chance = 20, duration = 4, tags = { "cond.body", "cond.bane", "cond.linger" } },
	["status.slowed"] = { chance = 50, duration = 3, tags = { "cond.body", "cond.bane", "cond.hinder" } },
	["status.stunned"] = { chance = 25, duration = 0.8, tags = { "cond.body", "cond.bane", "cond.stop" } },
} :: { [string]: Def }

function status.new(): Set
	return { active = {}, immune = 0, tick = 0 }
end

function status.chance(id: string, kCon: number): number
	return math.clamp(status.DEFS[id].chance - 2 * kCon, 5, 80)
end

function status.count(s: Set): number
	local c = 0
	for _ in s.active do
		c += 1
	end
	return c
end

function status.apply(s: Set, id: string): boolean
	if s.active[id] or status.count(s) >= tune.number(tuning, "status_max") then
		return false
	end
	if id == "status.stunned" and s.immune > 0 then
		return false
	end
	s.active[id] = status.DEFS[id].duration
	if id == "status.cut" then
		s.tick = 0
	end
	return true
end

function status.try(s: Set, id: string, kCon: number, blocked: boolean, roll: number): boolean
	return not blocked and roll < status.chance(id, kCon) and status.apply(s, id)
end

-- Advances timers and returns cut damage dealt this step.
function status.step(s: Set, dt: number): number
	local dmg = 0
	s.immune = math.max(0, s.immune - dt)
	if s.active["status.cut"] then
		s.tick += dt
		if s.tick >= 1 - 1e-6 then
			s.tick -= 1
			dmg = 1
		end
	end
	for id, left in s.active do
		left -= dt
		if left <= 1e-6 then
			s.active[id] = nil
			if id == "status.stunned" then
				s.immune = 4
			end
		else
			s.active[id] = left
		end
	end
	return dmg
end

function status.speedMult(s: Set): number
	if s.active["status.stunned"] then
		return 0
	end
	return if s.active["status.slowed"] then 0.75 else 1
end

function status.clear(s: Set)
	table.clear(s.active)
	s.immune, s.tick = 0, 0
end

return status
