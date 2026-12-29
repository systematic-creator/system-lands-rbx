--!strict
-- Ambush plans, triggers and the opener bonus (B122, spec 3.22).

local data = require("../../data/actions")
local movement = require("../movement")
local actions = require("../combat/actions")
local sight = require("./sight")
local notice = require("./notice")
local knockout = require("./knockout")
local targeting = require("../ai/targeting")

local ambush = {}
local A = data.ambush
ambush.MODES = { ready = "All in position", signal = "On my signal" }

function ambush.groupAlert(arena: any, t: any): boolean
	for _, o in arena.list do
		if
			o.side == "foe"
			and o.hostile
			and o.state == "up"
			and knockout.group(o) == knockout.group(t)
			and notice.alert(o.meter)
		then
			return true
		end
	end
	return false
end

-- Whether `t` can still take an opener.
function ambush.open(arena: any, t: any): boolean
	if not t or t.side ~= "foe" or t.ambushed or t.braced or (t.noAmbush or 0) > 0 then
		return false
	end
	return not ambush.groupAlert(arena, t)
end

-- Under direct control a strike counts when the attacker is sneaking or unseen.
function ambush.direct(arena: any, f: any, t: any): boolean
	if not ambush.open(arena, t) then
		return false
	end
	if f.mover.sneaking then
		return true
	end
	local seen = sight.sees(
		arena.field,
		{ x = t.mover.x, z = t.mover.z, fx = t.mover.facingX, fz = t.mover.facingZ },
		{ x = f.mover.x, z = f.mover.z, fx = 0, fz = 0, gait = if f.mover.moving then "walk" else "still" },
		t.factor,
		false
	)
	return not seen
end

-- Marks a strike that has just started as an opener.
function ambush.mark(f: any, t: any)
	if f.act and f.act.kind == "strike" then
		f.act.ambush = true
		t.ambushed = true
	end
end

-- After an opener lands.
function ambush.landed(t: any)
	t.ambushed = true
	t.cooldown = math.max(t.cooldown, 0) + A.targetDelay
	t.heavyCd += A.targetDelay
end

-- Re-arms enemies 60 s after they return to Unaware.
function ambush.rearm(arena: any, dt: number)
	for _, t in arena.list do
		if t.ambushed and t.state == "up" and t.meter and t.meter.state == "Unaware" then
			local pending = false
			for _, f in arena.list do
				pending = pending or (f.act ~= nil and f.act.ambush == true and f.act.target == t.id)
			end
			if not pending then
				t.calmFor = (t.calmFor or 0) + dt
				if t.calmFor >= A.again then
					t.ambushed, t.calmFor = nil, nil
				end
			end
		elseif t.ambushed then
			t.calmFor = nil
		end
	end
end

function ambush.plan(arena: any): any
	local s = arena.stealth
	if not s.plan then
		s.plan = { mode = "ready", orders = {}, live = false, t = 0 }
	end
	return s.plan
end

function ambush.count(plan: any): number
	local n = 0
	for _ in plan.orders do
		n += 1
	end
	return n
end

function ambush.assign(arena: any, f: any, t: any, kind: string): (boolean, string?)
	if kind ~= "Attack" and kind ~= "KnockOut" then
		return false, "Choose Attack or Knock out"
	elseif not f or f.state ~= "up" then
		return false, "That member can't join"
	elseif f.carrying then
		return false, "Set them down first"
	elseif not actions.canTarget(f, t) or t.hidden then
		return false, "Choose a known target"
	elseif ambush.groupAlert(arena, t) then
		return false, "They are already alert"
	end
	if kind == "KnockOut" then
		local why = knockout.valid(t)
		if why then
			return false, why
		end
	end
	local plan = ambush.plan(arena)
	if plan.live then
		return false, "An ambush is under way"
	end
	for id, o in plan.orders do
		if id ~= f.id and kind == "KnockOut" and o.kind == "KnockOut" and o.target == t.id then
			return false, "Only one knockout per target"
		end
	end
	plan.orders[f.id] = { kind = kind, target = t.id }
	return true, nil
end

function ambush.unassign(arena: any, id: string)
	local plan = arena.stealth.plan
	if plan then
		plan.orders[id] = nil
		if ambush.count(plan) == 0 then
			arena.stealth.plan = nil
		end
	end
end

function ambush.launch(arena: any): (boolean, string?)
	local plan = arena.stealth.plan
	if not plan or ambush.count(plan) == 0 then
		return false, "Give someone an ambush order first"
	elseif plan.live then
		return false, "An ambush is under way"
	end
	plan.live, plan.t, plan.readyAt = true, 0, nil
	for id in plan.orders do
		local f = arena.byId[id]
		if f then
			f.mover.sneaking = true
		end
	end
	return true, nil
end

function ambush.cancel(arena: any, why: string?)
	local plan = arena.stealth.plan
	if not plan then
		return
	end
	arena.stealth.plan = nil
	for id in plan.orders do
		local f = arena.byId[id]
		if f then
			movement.stop(f.mover)
		end
	end
	table.insert(arena.stealth.out, { type = "AmbushCancelled", id = "", reason = why or "Ambush cancelled" })
end

function ambush.inPlace(arena: any, f: any, t: any, kind: string): boolean
	if kind == "KnockOut" then
		return knockout.check(arena, f, t) == nil
	end
	return targeting.inReach(arena, f, t)
end

-- Where a member should stand.
function ambush.post(arena: any, _f: any, t: any, kind: string): (number, number)
	local m = t.mover
	if kind == "KnockOut" then
		local x, z = m.x - m.facingX * 0.9, m.z - m.facingZ * 0.9
		if movement.walkable(arena.terrain, x, z) then
			return x, z
		end
	end
	return m.x, m.z
end

-- Moves one waiting member. Called from the movement step.
function ambush.drive(arena: any, f: any, dt: number)
	local o = arena.stealth.plan.orders[f.id]
	local t = arena.byId[o.target]
	if not t or t.state ~= "up" or f.act then
		f.mover.moving = false
		return
	end
	if ambush.inPlace(arena, f, t, o.kind) then
		movement.stop(f.mover)
		actions.face(f, t.mover.x, t.mover.z)
		o.ready, o.x, o.z = true, f.mover.x, f.mover.z
		return
	end
	if o.ready then
		o.ready = false
	end
	if o.x and movement.distance(o.x, o.z, f.mover.x, f.mover.z) >= A.adjust then
		f.mover.moving = false
		o.lost = true
		return
	end
	o.lost = nil
	local x, z = ambush.post(arena, f, t, o.kind)
	targeting.moveTo(arena, f, x, z, dt)
end

-- Resolves every opener from one snapshot taken before anyone is alerted.
function ambush.fire(arena: any)
	local plan = arena.stealth.plan
	arena.stealth.plan = nil
	local ids = {}
	for id in plan.orders do
		table.insert(ids, id)
	end
	table.sort(ids)
	local bonus, taken = {}, {}
	for _, id in ids do
		local t = arena.byId[plan.orders[id].target]
		if t and bonus[t.id] == nil then
			bonus[t.id] = ambush.open(arena, t)
		end
	end
	-- Knockouts first, so no arrow is spent on a target being knocked out.
	for _, pass in { "KnockOut", "Attack" } do
		for _, id in ids do
			local o = plan.orders[id]
			local f, t = arena.byId[id], arena.byId[o.target]
			if o.kind == pass and f and t and not taken[t.id] and ambush.inPlace(arena, f, t, o.kind) then
				if pass == "KnockOut" then
					taken[t.id] = knockout.start(arena, f, t) or nil
				elseif actions.strike(arena, f, t, false, false) and bonus[t.id] then
					ambush.mark(f, t)
					bonus[t.id] = false
				end
			end
		end
	end
	table.insert(arena.stealth.out, { type = "AmbushStarted", id = "" })
end

function ambush.signal(arena: any): (boolean, string?)
	local plan = arena.stealth.plan
	if not plan or not plan.live then
		return false, "No ambush is waiting"
	end
	ambush.fire(arena)
	return true, nil
end

function ambush.step(arena: any, dt: number)
	local plan = arena.stealth.plan
	if not plan then
		return
	end
	local ready, total = 0, 0
	for id, o in plan.orders do
		local f, t = arena.byId[id], arena.byId[o.target]
		if t and ambush.groupAlert(arena, t) then
			ambush.cancel(arena, "Ambush discovered")
			return
		end
		if not f or f.state ~= "up" or not t or t.state ~= "up" then
			plan.orders[id] = nil
			continue
		end
		total += 1
		if o.ready then
			ready += 1
		elseif o.lost and plan.mode == "ready" then
			ambush.cancel(arena, "Target moved")
			return
		end
	end
	if total == 0 then
		ambush.cancel(arena, "Target moved")
		return
	end
	if not plan.live then
		return
	end
	plan.t += dt
	if plan.mode == "ready" then
		if ready == total then
			plan.readyAt = (plan.readyAt or 0) + dt
			if plan.readyAt > A.startDelay + 1e-6 then
				ambush.fire(arena)
			end
		else
			plan.readyAt = nil
			if plan.t > A.giveUp then
				ambush.cancel(arena, "Target moved")
			end
		end
	elseif plan.t >= A.remind and not plan.reminded then
		plan.reminded = true
		table.insert(arena.stealth.out, { type = "AmbushWaiting", id = "" })
	end
end

return ambush
