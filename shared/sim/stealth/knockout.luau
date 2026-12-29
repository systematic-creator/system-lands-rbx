--!strict
-- Non-lethal knockouts (B121, spec 3.22). A knocked-out fighter has state "ko", so it counts as defeated.

local data = require("../../data/actions")
local creatures = require("../../data/creatures")
local movement = require("../movement")
local actions = require("../combat/actions")
local formula = require("../combat/formula")
local sight = require("./sight")
local notice = require("./notice")
local noise = require("./noise")

local knockout = {}
local K = data.knockout

-- Whether this person may ever be knocked out right now. Ignores position.
function knockout.valid(t: any): string?
	if not t or t.side ~= "foe" then
		return "No one to knock out"
	end
	local def = creatures.foes[t.def]
	if not t.person or not def or not def.can_knock_out then
		return "That can't be knocked out"
	elseif t.child or t.essential or not t.hostile or t.withdrawn or t.hidden then
		return "You can't knock them out"
	elseif t.state ~= "up" then
		return "They are already out of the fight"
	elseif notice.alert(t.meter) then
		return "They are alert. Fight until they surrender."
	elseif (t.immune or 0) > 0 then
		return "They are wary for now"
	end
	return nil
end

function knockout.behind(f: any, t: any): boolean
	return formula.inArc(
		-t.mover.facingX,
		-t.mover.facingZ,
		f.mover.x - t.mover.x,
		f.mover.z - t.mover.z,
		120
	)
end

local function sees(arena: any, t: any, f: any): boolean
	local seen = sight.sees(
		arena.field,
		{ x = t.mover.x, z = t.mover.z, fx = t.mover.facingX, fz = t.mover.facingZ },
		{ x = f.mover.x, z = f.mover.z, fx = 0, fz = 0, gait = "sneak" },
		t.factor,
		notice.alert(t.meter)
	)
	return seen
end

function knockout.check(arena: any, f: any, t: any): string?
	local why = knockout.valid(t)
	if why then
		return why
	elseif f.carrying then
		return "Set them down first"
	elseif f.state ~= "up" or f.act then
		return "Not ready"
	elseif not f.mover.sneaking then
		return "Sneak first"
	elseif actions.dist(f, t) > data.reach + 1e-6 then
		return "Get closer"
	elseif math.abs((f.y or 0) - (t.y or 0)) > 0.5 then
		return "Out of reach"
	elseif sight.crosses(arena.field.blocks, f.mover.x, f.mover.z, t.mover.x, t.mover.z, false) then
		return "Something is in the way"
	elseif not knockout.behind(f, t) or sees(arena, t, f) then
		return "Get behind them"
	end
	for _, o in arena.list do
		if o.act and o.act.kind == "knockout" and o.act.target == t.id then
			return "Someone is already doing that"
		end
	end
	return nil
end

function knockout.start(arena: any, f: any, t: any): (boolean, string?)
	local why = knockout.check(arena, f, t)
	if why then
		return false, why
	end
	movement.stop(f.mover)
	actions.face(f, t.mover.x, t.mover.z)
	f.blocking = false
	f.act = { kind = "knockout", target = t.id, left = K.seconds, total = K.seconds, hp = f.hp }
	t.held = f.id
	return true, nil
end

-- Ends an attempt early. Returns true when it stayed silent.
function knockout.interrupt(arena: any, f: any, cancelled: boolean?): boolean
	local act = f.act
	if not act or act.kind ~= "knockout" then
		return true
	end
	f.act = nil
	local t = arena.byId[act.target]
	if t then
		t.held = nil
	end
	if cancelled and act.total - act.left <= K.silentCancel + 1e-6 then
		return true
	end
	if t and t.state == "up" then
		notice.attacked(t.meter, f.mover.x, f.mover.z)
		t.focus = f.id
		noise.burst(arena, f.mover.x, f.mover.z, K.interruptNoise, t)
	end
	table.insert(arena.stealth.out, { type = "KnockoutFailed", id = f.id })
	return false
end

-- Called each step while an attempt runs.
function knockout.watch(arena: any, f: any)
	local act = f.act
	local t = arena.byId[act.target]
	if not t or t.state ~= "up" then
		f.act = nil
		if t then
			t.held = nil
		end
	elseif f.hp < act.hp or notice.alert(t.meter) or sees(arena, t, f) then
		knockout.interrupt(arena, f)
	end
end

function knockout.apply(t: any, left: number?)
	actions.fall(t, "ko")
	t.ko = left or K.lasts
	t.held = nil
	t.focus = nil
	t.meter = notice.new()
end

function knockout.finish(arena: any, f: any, act: any)
	local t = arena.byId[act.target]
	if not t then
		return
	end
	t.held = nil
	if t.state ~= "up" then
		return
	end
	f.fatigue = math.min(100, f.fatigue + K.fatigue)
	knockout.apply(t)
	table.insert(arena.stealth.out, { type = "KnockedOut", id = f.id, target = t.id })
end

-- Nearest valid target within `range`.
function knockout.nearest(arena: any, f: any, range: number, ready: boolean?): any
	local best, bd = nil, range
	for _, t in arena.list do
		local d = actions.dist(f, t)
		if d <= bd and not (if ready then knockout.check(arena, f, t) else knockout.valid(t)) then
			best, bd = t, d
		end
	end
	return best
end

function knockout.group(t: any): string
	return t.group or "test"
end

function knockout.alliesLeft(arena: any, t: any): boolean
	for _, o in arena.list do
		if
			o ~= t
			and o.side == "foe"
			and o.hostile
			and o.state == "up"
			and knockout.group(o) == knockout.group(t)
		then
			return true
		end
	end
	return false
end

function knockout.wake(arena: any, t: any, by: any?)
	if t.state ~= "ko" then
		return
	end
	t.state, t.ko, t.immune = "up", nil, K.immune
	t.meter = notice.new()
	if by and by.side == "party" then
		notice.attacked(t.meter, by.mover.x, by.mover.z)
		t.focus = by.id
	elseif not knockout.alliesLeft(arena, t) then
		-- Alone on waking: they offer Talk, Let go or Leave.
		t.hostile, t.spared = false, true
	else
		notice.investigate(t.meter, K.wakeMeter, t.mover.x, t.mover.z)
		notice.arrived(t.meter)
	end
	table.insert(arena.stealth.out, { type = "Woke", id = t.id })
end

-- Timers, immunity and allies waking a knocked-out friend.
function knockout.step(arena: any, dt: number)
	for _, t in arena.list do
		if t.immune then
			t.immune -= dt
			if t.immune <= 0 then
				t.immune = nil
			end
		end
		if t.state == "ko" then
			t.ko -= dt
			if t.ko <= 1e-6 then
				knockout.wake(arena, t)
			elseif not t.carriedBy then
				knockout.rescue(arena, t)
			end
		end
	end
end

function knockout.rescue(arena: any, t: any)
	for _, e in arena.list do
		if
			e ~= t
			and e.side == "foe"
			and e.person
			and e.hostile
			and e.state == "up"
			and knockout.group(e) == knockout.group(t)
		then
			if (e.act and e.act.kind == "wake" and e.act.target == t.id) or e.waking == t.id then
				return
			end
		end
	end
	for _, e in arena.list do
		if
			e.side == "foe"
			and e.person
			and e.hostile
			and e.state == "up"
			and not e.act
			and not e.held
			and not e.waking
			and knockout.group(e) == knockout.group(t)
			and not notice.alert(e.meter)
			and (e.tier or "full") == "full"
		then
			local seen = sight.sees(
				arena.field,
				{ x = e.mover.x, z = e.mover.z, fx = e.mover.facingX, fz = e.mover.facingZ },
				{ x = t.mover.x, z = t.mover.z, fx = 0, fz = 0, gait = "still" },
				e.factor,
				false
			)
			if seen then
				e.waking, e.wakingFor = t.id, 0
				return
			end
		end
	end
end

function knockout.startWake(e: any, t: any)
	movement.stop(e.mover)
	e.waking = nil
	e.act = { kind = "wake", target = t.id, left = K.wakeBy, total = K.wakeBy }
end

return knockout
