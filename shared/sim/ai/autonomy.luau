--!strict
-- Field presets and priority rules on top of the companion AI (B138, spec 3.23, D65).
-- arena.heal(healer, target, apply) answers whether healing is possible, and does it when apply is true.

local d = require("../../data/autonomy")
local movement = require("../movement")
local actions = require("../combat/actions")
local targeting = require("./targeting")
local companion = require("./companion")

local auto = {}
local RULE_REACH = 12

local function fighting(o: any): boolean
	return o.meter ~= nil and (o.meter.state == "Alerted" or o.meter.state == "Searching")
end
local function frac(f: any): number
	return f.hp / math.max(f.maxHp, 1)
end
local function near(arena: any, f: any, c: any, r: number, test: ((any) -> boolean)?): any
	return targeting.nearest(arena, f, c.mover.x, c.mover.z, r, function(o)
		return fighting(o) and (test == nil or test(o))
	end)
end

local function away(arena: any, f: any, t: any, dt: number)
	local dist = math.max(actions.dist(f, t), 0.1)
	f.blocking = false
	movement.steer(
		f.mover,
		arena.terrain,
		(f.mover.x - t.mover.x) / dist,
		(f.mover.z - t.mover.z) / dist,
		movement.speed(f.mover, arena.terrain),
		dt
	)
end

local function flee(arena: any, f: any, dt: number): boolean
	local t = near(arena, f, f, 8)
	if not t then
		return false
	end
	away(arena, f, t, dt)
	return true
end

local function heal(arena: any, f: any, below: number, selfOnly: boolean, dt: number): boolean
	if not arena.heal or (f.healCd or 0) > 0 then
		return false
	end
	local best = nil
	for _, o in arena.list do
		if
			o.side == f.side
			and o.state == "up"
			and (not selfOnly or o == f)
			and frac(o) < below
			and actions.dist(f, o) <= RULE_REACH
			and (not best or frac(o) < frac(best))
			and arena.heal(f, o, false)
		then
			best = o
		end
	end
	if not best then
		return false
	end
	f.blocking = false
	if actions.dist(f, best) <= d.heal.reach then
		movement.stop(f.mover)
		if arena.heal(f, best, true) then
			f.healCd = d.heal.cooldown
		end
	else
		targeting.moveTo(arena, f, best.mover.x, best.mover.z, dt)
	end
	return true
end

local function attack(arena: any, f: any, t: any, dt: number, guard: boolean?): boolean
	if not t then
		return false
	end
	companion.engage(arena, f, t, dt, true, guard)
	return true
end

local function rule(arena: any, f: any, leader: any, c: any, id: string, dt: number): boolean
	local r = d.rule[id]
	if id == "heal_ally" or id == "heal_self" then
		return heal(arena, f, r.below, id == "heal_self", dt)
	elseif id == "flee" then
		return frac(f) < r.below and flee(arena, f, dt)
	elseif id == "focus" then
		local t = leader and leader ~= f and leader.aim and arena.byId[leader.aim]
		return actions.canTarget(f, t)
			and fighting(t)
			and actions.dist(c, t) <= RULE_REACH
			and attack(arena, f, t, dt)
	elseif id == "weakest" then
		local best = nil
		for _, o in arena.list do
			if
				actions.canTarget(f, o)
				and not o.hidden
				and fighting(o)
				and actions.dist(c, o) <= RULE_REACH
			then
				if not best or o.hp < best.hp then
					best = o
				end
			end
		end
		return attack(arena, f, best, dt)
	elseif id == "protect" then
		return attack(
			arena,
			f,
			near(arena, f, c, RULE_REACH, function(o)
				local v = o.focus and arena.byId[o.focus]
				return v ~= nil and v ~= f and v.side == f.side and v.state == "up"
			end),
			dt
		)
	end
	return false
end

-- Same contract as companion.step. cfg = { preset, rules }.
function auto.step(arena: any, f: any, leader: any, cfg: any, dt: number): boolean
	if f.act then
		f.mover.moving = false
		return true
	end
	f.helping = nil
	local p: any = (d.preset[cfg.preset] or d.preset[d.DEFAULT]) :: any
	local ally = companion.downedAlly(arena, f)
	if ally and (p.id ~= "Aggressive" or not near(arena, f, ally, 3)) then
		f.helping = ally.id
		companion.reviveAlly(arena, f, ally, dt)
		return true
	end
	local c = if leader and leader.state == "up" then leader else f
	for _, id in cfg.rules do
		if rule(arena, f, leader, c, id, dt) then
			return true
		end
	end
	local reach = p.reach + (if f.weapon.ranged then 2 else 0)
	local t = nil
	if p.id == "Defensive" then
		t = near(arena, f, c, reach, function(o)
			return o.focus == c.id
		end) or near(arena, f, c, reach)
	elseif p.id == "Support" then
		if heal(arena, f, p.heal, false, dt) then
			return true
		end
		t = near(arena, f, c, reach)
	elseif p.id == "Cautious" then
		if frac(f) < p.flee and flee(arena, f, dt) then
			return true
		end
		t = near(arena, f, c, reach)
		local close = t and near(arena, f, f, 4, function(o)
			return not o.weapon.ranged
		end)
		if close and (f.weapon.ranged or f.cooldown > 0.3) then
			away(arena, f, close, dt)
			return true
		end
	elseif p.id == "Stealthy" then
		t = near(arena, f, c, reach, function(o)
			return o.focus ~= f.id or f.lastHitBy == o.id
		end)
	else
		t = near(arena, f, c, reach)
	end
	if t then
		return attack(arena, f, t, dt, p.id == "Defensive")
	end
	f.blocking = false
	return false
end

-- Whether a Stealthy member should sneak now.
function auto.shouldSneak(arena: any, f: any): boolean
	return targeting.nearest(arena, f, f.mover.x, f.mover.z, d.sneakNear, function(o)
		return o.meter ~= nil and not fighting(o)
	end) ~= nil
end

return auto
