--!strict
-- Enemy perception, investigation and fighting (B034, B118, spec 3.10 and 3.22).

local tune = require("../../core/tune")
local tuning = require("../../data/tuning")
local stats = require("../../system/stats")
local movement = require("../movement")
local actions = require("../combat/actions")
local sight = require("../stealth/sight")
local notice = require("../stealth/notice")
local targeting = require("./targeting")

local enemy = {}
local LEASH = tune.number(tuning, "enemy_leash")
local MAX_ACTIVE = tune.number(tuning, "enemy_max_active")

function enemy.gait(f: any): string
	local m = f.mover
	if not m.moving then
		return "still"
	elseif m.sneaking then
		return "sneak"
	elseif m.sprinting and m.canSprint then
		return "sprint"
	end
	return "walk"
end

local function body(f: any): sight.Body
	return { x = f.mover.x, z = f.mover.z, fx = f.mover.facingX, fz = f.mover.facingZ, gait = enemy.gait(f) }
end

function enemy.engagedCount(arena: any): number
	local c = 0
	for _, o in arena.list do
		if o.side == "foe" and o.state == "up" and o.meter and notice.alert(o.meter) then
			c += 1
		end
	end
	return c
end

function enemy.onAttacked(t: any, by: any)
	if t.meter and t.hostile then
		notice.attacked(t.meter, by.mover.x, by.mover.z)
		t.focus = by.id
	end
end

-- One detection tick over up to 4 nearest party members.
function enemy.perceive(arena: any, e: any, dt: number)
	local cands = {}
	for _, o in arena.list do
		if o.side == "party" and o.state == "up" and actions.dist(e, o) <= 14 then
			table.insert(cands, o)
		end
	end
	table.sort(cands, function(a, b)
		return actions.dist(e, a) < actions.dist(e, b)
	end)
	local me = body(e)
	local best, who = 0, nil
	for i = 1, math.min(#cands, notice.MAX_TARGETS) do
		local o = cands[i]
		local tb = body(o)
		local seen, d, range = sight.sees(arena.field, me, tb, e.factor, notice.alert(e.meter))
		if seen then
			local gait = tb.gait :: string
			local conceal =
				notice.concealment(stats.kOf(o.stats, "AGILITY"), stats.kOf(o.stats, "DEX"), o.stealth, gait)
			local rate = notice.fillRate(d, range, gait, notice.skill(e.perception, conceal))
			if rate > best then
				best, who = rate, o
			end
		end
	end
	if best > 0 and not notice.alert(e.meter) and enemy.engagedCount(arena) >= MAX_ACTIVE then
		best = math.min(best, math.max(0, 99 - e.meter.value) / dt)
	end
	local far = movement.distance(e.mover.x, e.mover.z, e.homeX, e.homeZ) > LEASH
	local heard, src = 0, who
	if arena.hear then
		local h, by = arena.hear(arena, e)
		heard = h
		if h > best then
			src = by
			who = who or by
		end
	end
	local changed = notice.step(e.meter, dt, best, heard, src and src.mover.x, src and src.mover.z, far)
	if who and (not e.focus or not actions.up(arena.byId[e.focus]) or changed) then
		e.focus = who.id
	end
	if changed == "Calm" then
		e.act = nil
		e.focus = nil
	end
end

function enemy.step(arena: any, e: any, dt: number)
	if e.state ~= "up" then
		return
	end
	if e.act then
		e.mover.moving = false
		return
	end
	if arena.drive and arena.drive(arena, e, dt) then
		return
	end
	local m = e.meter
	local s = m.state
	if s == "Alerted" then
		local t = e.focus and arena.byId[e.focus]
		if not actions.canTarget(e, t) then
			t = targeting.nearest(arena, e, e.mover.x, e.mover.z, 12)
			e.focus = t and t.id
		end
		if not t then
			notice.calm(m)
			return
		end
		local heavy = e.heavy ~= nil
			and e.heavyCd <= 0
			and targeting.inReach(arena, e, t, e.heavy)
			and not actions.heavyOn(arena, t.id)
		if heavy then
			if actions.strike(arena, e, t, true, false) then
				if e.style == "charger" then
					e.act.charge = true
				end
				e.heavyCd = e.heavy.every
				movement.stop(e.mover)
			end
		elseif targeting.inReach(arena, e, t) then
			movement.stop(e.mover)
			actions.face(e, t.mover.x, t.mover.z)
			actions.strike(arena, e, t, false, false)
		elseif e.style == "harrier" and actions.dist(e, t) < 5 then
			-- Harriers swing toward the target's flank.
			local fx, fz = t.mover.x - t.mover.facingX * 0.8, t.mover.z - t.mover.facingZ * 0.8
			if movement.walkable(arena.terrain, fx, fz) and actions.dist(e, t) > 2.5 then
				targeting.moveTo(arena, e, fx, fz, dt)
			else
				targeting.moveTo(arena, e, t.mover.x, t.mover.z, dt)
			end
		else
			targeting.moveTo(arena, e, t.mover.x, t.mover.z, dt)
		end
	elseif s == "Investigating" or s == "Searching" then
		if movement.distance(e.mover.x, e.mover.z, m.x, m.z) > 1 then
			targeting.moveTo(arena, e, m.x, m.z, dt, 0.8)
		else
			notice.arrived(m)
			e.mover.moving = false
		end
	elseif s == "Suspicious" then
		-- Stops for 1 s and faces the last known position.
		e.mover.moving = false
		if m.timer <= tune.number(tuning, "notice_pause") + 0.2 then
			actions.face(e, m.x, m.z)
		end
	elseif movement.distance(e.mover.x, e.mover.z, e.homeX, e.homeZ) > 0.5 then
		targeting.moveTo(arena, e, e.homeX, e.homeZ, dt)
	else
		e.mover.moving = false
		if e.homeFx then
			e.mover.facingX, e.mover.facingZ = e.homeFx, e.homeFz
		end
	end
end

return enemy
