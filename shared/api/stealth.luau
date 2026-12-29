--!strict
-- Connects noise, knockouts, carrying, alerts and ambushes to a saved play state (B120-B126, B132-B135).

local tune = require("../core/tune")
local tuning = require("../data/tuning")
local data = require("../data/actions")
local stats = require("../system/stats")
local orders = require("../sim/orders")
local party = require("../sim/party")
local actions = require("../sim/combat/actions")
local encounter = require("../sim/combat/encounter")
local enemy = require("../sim/ai/enemy")
local targeting = require("../sim/ai/targeting")
local sight = require("../sim/stealth/sight")
local notice = require("../sim/stealth/notice")
local noise = require("../sim/stealth/noise")
local knockout = require("../sim/stealth/knockout")
local carry = require("../sim/stealth/carry")
local alerts = require("../sim/stealth/alerts")
local schedule = require("../sim/stealth/schedule")
local ambush = require("../sim/stealth/ambush")
local save = require("../sim/stealth/save")
local contracts = require("./contracts")

local stealth = {}
local MAX_ACTIVE = tune.number(tuning, "enemy_max_active")

local WORDS: { [string]: string } = {
	KnockedOut = "Knocked out",
	KnockoutFailed = "Knockout interrupted!",
	Woke = "They woke up",
	Distracted = "Someone heard the pebble",
	AlertCall = "A call for help!",
	AmbushStarted = "Ambush!",
	AmbushWaiting = "Your ambush is still waiting",
	Opener = "Ambush opener!",
}

local function solo(a: any, f: any): boolean
	for _, o in a.list do
		if o ~= f and o.side == "party" and o.state == "up" and actions.dist(f, o) <= data.ambush.solo then
			return false
		end
	end
	return true
end

-- Arena-level rules, usable without a play state.
function stealth.attach(a: any)
	local s: any = {
		out = {},
		calls = {},
		paid = {},
		distractCd = 0,
		level = 0,
		near = {},
		groups = {},
		gov = schedule.governor(),
	}
	a.stealth = s
	a.acts = {
		knockout = knockout.finish,
		pickup = carry.finish,
		setdown = function(arena: any, f: any)
			carry.release(arena, f)
		end,
		distract = noise.land,
		wake = function(arena: any, _e: any, act: any)
			local t = arena.byId[act.target]
			if t and not t.carriedBy then
				knockout.wake(arena, t)
			end
		end,
	}
	a.hear = function(arena: any, e: any)
		return noise.listen(arena, e, enemy.gait)
	end
	a.onHurtKo = function(arena: any, t: any, by: any?)
		knockout.wake(arena, t, by)
	end
	a.onOpener = function(arena: any, f: any, t: any)
		ambush.landed(t)
		if f.side == "party" then
			table.insert(arena.stealth.out, { type = "Opener", id = f.id, target = t.id })
		end
	end
	a.onAttacked = function(t: any, by: any)
		enemy.onAttacked(t, by)
		if by.side == "party" and by.weapon.ranged then
			noise.burst(a, by.mover.x, by.mover.z, data.noise.shot, t)
		end
	end
	a.detect = function(arena: any, dt: number)
		local began = if s.now then s.now() else 0
		schedule.step(arena, dt, function(ar: any, e: any, step: number)
			-- Barkcutters lying in wait hold still until their ambush springs.
			if not e.lurk then
				enemy.perceive(ar, e, step)
			end
		end)
		if s.now then
			local ms = (s.now() - began) * 1000
			s.level = schedule.govern(s.gov, dt, ms, ms)
		end
	end
	a.drive = function(arena: any, e: any, dt: number): boolean
		if e.held then
			local h = arena.byId[e.held]
			if h and h.act and h.act.kind == "knockout" and h.act.target == e.id then
				e.mover.moving = false
				return true
			end
			e.held = nil
		end
		if e.waking then
			local t = arena.byId[e.waking]
			e.wakingFor += dt
			if not t or t.state ~= "ko" or t.carriedBy or notice.alert(e.meter) or e.wakingFor > 10 then
				e.waking = nil
			elseif actions.dist(e, t) <= 1.2 then
				knockout.startWake(e, t)
				return true
			else
				targeting.moveTo(arena, e, t.mover.x, t.mover.z, dt, 0.8)
				return true
			end
		end
		return false
	end
	return s
end

-- Rules that run after the encounter step.
function stealth.step(a: any, dt: number)
	local s = a.stealth
	s.distractCd = math.max(0, s.distractCd - dt)
	if s.ring then
		s.ring.left -= dt
		if s.ring.left <= 0 then
			s.ring = nil
		end
	end
	for _, f in a.list do
		if f.act and f.act.kind == "knockout" then
			knockout.watch(a, f)
		end
	end
	knockout.step(a, dt)
	carry.step(a)
	alerts.step(a, dt, MAX_ACTIVE, function()
		return enemy.engagedCount(a)
	end)
	ambush.step(a, dt)
	ambush.rearm(a, dt)
end

-- Watches for unnoticed passage and reports it through `pay`.
function stealth.track(a: any, pay: (kind: string, f: any, e: any) -> ())
	local s = a.stealth
	for _, e in a.list do
		if e.side ~= "foe" or not e.hostile or e.state ~= "up" or (e.tier or "full") ~= "full" then
			continue
		end
		local range = sight.range(e.factor, a.field.dark, false)
		local g = knockout.group(e)
		local grp = s.groups[g]
		if not grp then
			grp = { alerted = false, inside = false }
			s.groups[g] = grp
		end
		if notice.alert(e.meter) then
			grp.alerted = true
		end
		for _, f in a.list do
			if f.side == "party" and f.state == "up" then
				local key = f.id .. "/" .. e.id
				local d = actions.dist(f, e)
				if d <= range then
					if not s.near[key] and f.mover.sneaking and e.meter.state == "Unaware" then
						s.near[key] = "clean"
					end
					if s.near[key] and e.meter.state ~= "Unaware" then
						s.near[key] = "seen"
					end
					if f.mover.sneaking then
						grp.inside, grp.who, grp.e = true, f.id, e.id
					end
				elseif s.near[key] and d > range + 1 then
					if s.near[key] == "clean" and e.meter.state == "Unaware" then
						pay("stealth.unnoticed", f, e)
					end
					s.near[key] = nil
				end
			end
		end
	end
	for g, grp in s.groups do
		if grp.inside then
			local close, live = false, false
			for _, e in a.list do
				if e.side == "foe" and e.hostile and e.state == "up" and knockout.group(e) == g then
					live = true
					close = close or schedule.distance(a, e) < 14
				end
			end
			if not close then
				grp.inside = false
				local f, e = a.byId[grp.who], a.byId[grp.e]
				if live and not grp.alerted and f and e then
					pay("stealth.passed", f, e)
				end
			end
		end
	end
end

-- Refreshes cached per-character values from the progression contract.
function stealth.refresh(st: any)
	local a = st.extra.combat
	for _, f in a.list do
		if f.side == "party" then
			sight.observe(f, contracts.prof(st, f.id, contracts.PROFS.observation))
			f.stealth = contracts.prof(st, f.id, contracts.PROFS.stealth)
			f.noisePerk = contracts.noisePerk(st, f.id)
			f.sneakNoise =
				contracts.sneakNoise(st, f.id, stats.kOf(f.stats, "AGILITY"), stats.kOf(f.stats, "DEX"))
		elseif f.person and contracts.has(st, "progress", "profLevel") then
			sight.observe(f, contracts.prof(st, f.id, contracts.PROFS.observation))
		end
	end
end

function stealth.install(st: any): any
	local p, w, a = st.party, st.extra.world, st.extra.combat
	local s = stealth.attach(a)
	save.read(a, w.base.stealth)
	table.insert(w.writers, function(out: any)
		out.stealth = save.write(a, out.stealth or {})
	end)
	stealth.refresh(st)
	st.extra.contracts.refresh = function()
		stealth.refresh(st)
	end

	local function leader(): any
		return a.byId[(if p.controlled then p.byId[p.controlled] else p.members[1]).id]
	end
	local function member(id: string?): any
		if id == nil or id == "all" then
			return leader()
		end
		return p.byId[id] and a.byId[id]
	end
	local function pay(kind: string, f: any, e: any, extra: any?)
		local g = knockout.group(e)
		local key = kind
			.. ":"
			.. (if kind == "stealth.knockout" or kind == "stealth.opener" then e.id else g)
		if save.pay(s, key) then
			contracts.emit(st, {
				kind = kind,
				who = f.id,
				target = e.id,
				group = g,
				solo = solo(a, f),
				assisted = extra,
			})
		end
	end
	s.pay = pay

	local function inPlan(id: string): boolean
		return s.plan ~= nil and s.plan.live and s.plan.orders[id] ~= nil
	end

	-- Movement and orders.
	local override = p.override
	p.override = function(m: any, o: any, dt: number): boolean
		local f = a.byId[m.id]
		local act = f.act
		if act and m.id == p.controlled and (p.steerX ~= 0 or p.steerZ ~= 0) then
			if act.kind == "knockout" then
				knockout.interrupt(a, f, true)
			elseif act.kind == "pickup" then
				f.act = nil
			end
		end
		if f.state == "up" and not f.act and not f.status.active["status.stunned"] then
			if inPlan(m.id) then
				-- Queued moves to cover run first.
				if o and m.id ~= p.controlled then
					return false
				end
				ambush.drive(a, f, dt)
				return true
			end
			if m.id ~= p.controlled and (f.carrying or (m.mover.sneaking and not f.lastHitBy)) then
				return false
			end
		end
		return override(m, o, dt)
	end

	local check = p.checkOrder
	p.checkOrder = function(m: any, kind: string, target: string?): string?
		local f = a.byId[m.id]
		local t = target and a.byId[target]
		if kind == "SetDown" then
			return if f.carrying then nil else "Not carrying anyone"
		elseif f.carrying then
			return "Set them down first"
		elseif kind == "KnockOut" then
			t = t or knockout.nearest(a, f, data.approach)
			return knockout.valid(t)
		elseif kind == "PickUp" then
			t = t or carry.nearest(a, f, data.approach)
			return if t and t.state == "ko" and not t.carriedBy then nil else "No one to pick up"
		elseif kind == "Distract" then
			return if s.distractCd > 0 then noise.canDistract(a, f) else nil
		end
		return check(m, kind, target)
	end

	local function tossPoint(f: any, o: any): (number, number)
		if o.x and o.z then
			return o.x, o.z
		end
		-- Without a point, toss to the far side of the nearest watcher.
		local t = targeting.nearest(a, f, f.mover.x, f.mover.z, 16)
		if t then
			local d = math.max(actions.dist(f, t), 0.1)
			local ux, uz = (t.mover.x - f.mover.x) / d, (t.mover.z - f.mover.z) / d
			return t.mover.x - uz * 4 + ux, t.mover.z + ux * 4 + uz
		end
		return f.mover.x + f.mover.facingX * 5, f.mover.z + f.mover.facingZ * 5
	end

	local function approach(kind: string)
		return function(_p: any, m: any, o: any, dt: number): string
			local f = a.byId[m.id]
			if o.done then
				return "done"
			end
			if not o.started then
				local t = if o.target
					then a.byId[o.target]
					elseif kind == "KnockOut" then knockout.nearest(a, f, data.approach)
					else carry.nearest(a, f, data.approach)
				if not t then
					return "invalid"
				end
				o.target, o.started, o.t = t.id, true, 0
				if kind == "KnockOut" then
					m.mover.sneaking = true
				end
			end
			local t = a.byId[o.target]
			o.t = (o.t or 0) + dt
			if kind == "KnockOut" then
				if knockout.valid(t) or o.t > data.ambush.giveUp then
					return "invalid"
				end
			elseif not t or t.state ~= "ko" or t.carriedBy or o.t > data.ambush.giveUp then
				return "invalid"
			end
			local ok
			if kind == "KnockOut" then
				ok = knockout.start(a, f, t)
			elseif actions.dist(f, t) <= 1.2 then
				ok = carry.start(a, f, t)
			end
			if ok then
				o.done = true
				m.holding = true
				return "running"
			end
			local x, z = ambush.post(a, f, t, kind)
			targeting.moveTo(a, f, x, z, dt)
			return "running"
		end
	end
	p.handlers.KnockOut = approach("KnockOut")
	p.handlers.PickUp = approach("PickUp")
	p.handlers.SetDown = function(_p: any, m: any): string
		return if carry.startDown(a.byId[m.id]) then "done" else "invalid"
	end
	p.handlers.Distract = function(_p: any, m: any, o: any): string
		local f = a.byId[m.id]
		return if noise.distract(a, f, tossPoint(f, o)) then "done" else "invalid"
	end
	p.handlers.Sneak = function(_p: any, m: any): string
		m.mover.sneaking, m.mover.sprinting = true, false
		return "done"
	end

	-- Direct actions. In top-down, or for another member, they become orders.
	st.commands.StealthAct = function(cmd: any): (boolean, string?)
		local f = member(cmd.member)
		if not f then
			return false, "No such party member"
		end
		local kind = cmd.kind
		if kind ~= "KnockOut" and kind ~= "PickUp" and kind ~= "SetDown" and kind ~= "Distract" then
			return false, "Unknown action"
		end
		if f.id ~= p.controlled then
			local ok, why = party.order(p, f.id, kind, cmd.x, cmd.z, cmd.target, st.clock.speed == 0)
			return ok, why
		elseif st.clock.speed == 0 then
			return false, "Resume time first"
		elseif f.state ~= "up" then
			return false, "Downed. Switch to another member."
		end
		local t = cmd.target and a.byId[cmd.target]
		if kind == "KnockOut" then
			return knockout.start(
				a,
				f,
				t or knockout.nearest(a, f, data.reach, true) or knockout.nearest(a, f, 4)
			)
		elseif kind == "PickUp" then
			return carry.start(a, f, t or carry.nearest(a, f, 4))
		elseif kind == "SetDown" then
			return carry.startDown(f)
		end
		return noise.distract(a, f, tossPoint(f, cmd))
	end

	local function context(f: any): (string?, string?, any)
		if f.state ~= "up" or f.act then
			return nil, nil, nil
		elseif f.carrying then
			return "SetDown", "Set down", nil
		end
		local t = knockout.nearest(a, f, data.reach, true)
		if t then
			return "KnockOut", "Knock out (" .. data.knockout.lawful .. ")", t
		end
		t = carry.nearest(a, f, data.reach)
		if t then
			return "PickUp", "Pick up", t
		end
		for _, o in a.list do
			if o.spared and o.state == "up" and actions.dist(f, o) <= 2.5 and not a.active then
				return "Spared", "Talk to " .. o.name, o
			end
		end
		return nil, nil, nil
	end
	s.context = context

	local function sparedSheet(out: { any }, t: any, text: string?)
		table.insert(out, {
			type = "Sheet",
			kind = "dialogue",
			body = {
				id = t.id,
				name = t.name,
				level = "Seen",
				text = text or 'They rub their head and raise empty hands. "All right. I\'m done here."',
				options = { "Talk", "Let go", "Leave" },
			},
		})
	end

	local interact = st.commands.Interact
	st.commands.Interact = function(cmd: any, out: { any }): (boolean, string?)
		local f = leader()
		if st.clock.speed ~= 0 then
			local kind, _, t = context(f)
			if kind == "SetDown" then
				return carry.startDown(f)
			elseif kind == "KnockOut" then
				return knockout.start(a, f, t)
			elseif kind == "PickUp" then
				return carry.start(a, f, t)
			elseif kind == "Spared" then
				sparedSheet(out, t)
				return true, nil
			end
		end
		return interact(cmd, out)
	end

	local talk = st.commands.Talk
	st.commands.Talk = function(cmd: any, out: { any }): (boolean, string?)
		local f = leader()
		carry.release(a, f)
		local t = a.byId[cmd.id]
		if t and t.spared then
			if actions.dist(f, t) > 4 then
				return false, "Move closer to talk"
			end
			if cmd.choice == 0 then
				sparedSheet(out, t)
			elseif cmd.choice == 1 then
				sparedSheet(
					out,
					t,
					'"The tolls were never my idea. Let me walk, and you won\'t see me again."'
				)
			else
				if cmd.choice == 2 then
					encounter.remove(a, t.id)
					table.insert(out, { type = "Notice", text = t.name .. " withdraws" })
					if s.onLetGo then
						s.onLetGo(t)
					end
				end
				table.insert(out, { type = "Sheet", kind = "dialogue", body = { closed = true } })
			end
			return true, nil
		end
		return talk(cmd, out)
	end
	local trade = st.commands.Trade
	st.commands.Trade = function(cmd: any, out: { any }): (boolean, string?)
		carry.release(a, leader())
		return trade(cmd, out)
	end

	local attack = st.commands.Attack
	st.commands.Attack = function(cmd: any, out: { any }): (boolean, string?)
		local f = p.controlled and a.byId[p.controlled]
		local before = f and f.act
		local ok, why = attack(cmd, out)
		if f and f.act and f.act ~= before and f.act.kind == "strike" and f.act.target then
			local t = a.byId[f.act.target]
			if t and ambush.direct(a, f, t) then
				ambush.mark(f, t)
			end
		end
		return ok, why
	end
	local dodge = st.commands.Dodge
	st.commands.Dodge = function(cmd: any, out: { any }): (boolean, string?)
		local f = p.controlled and a.byId[p.controlled]
		if f and f.act and f.act.kind == "knockout" and st.clock.speed ~= 0 then
			knockout.interrupt(a, f, true)
			return true, nil
		end
		local ok, why = dodge(cmd, out)
		if ok and f then
			carry.release(a, f)
		end
		return ok, why
	end
	local steer = st.commands.Steer
	st.commands.Steer = function(cmd: any, out: { any }): (boolean, string?)
		local f = p.controlled and a.byId[p.controlled]
		if f and f.carrying then
			cmd.sprint = false
		end
		if f and inPlan(f.id) and (cmd.dx ~= 0 or cmd.dz ~= 0) then
			ambush.cancel(a)
		end
		return steer(cmd, out)
	end
	local clear = st.commands.ClearOrders
	st.commands.ClearOrders = function(cmd: any, out: { any }): (boolean, string?)
		if s.plan and (cmd.member == "all" or s.plan.orders[cmd.member]) then
			ambush.cancel(a)
		end
		return clear(cmd, out)
	end

	-- Ambush planner.
	local function planSheet(): any
		local plan = s.plan
		local rows, targets = {}, {}
		local l = leader()
		for _, t in a.list do
			if
				actions.canTarget(l, t)
				and not t.hidden
				and (t.tier or "full") == "full"
				and actions.dist(l, t) <= data.approach
				and #targets < 6
			then
				table.insert(targets, {
					id = t.id,
					name = t.name,
					d = math.floor(actions.dist(l, t) + 0.5),
					ko = knockout.valid(t) == nil,
					state = t.meter.state,
				})
			end
		end
		for _, m in p.members do
			local f = a.byId[m.id]
			local o = plan and plan.orders[m.id]
			local row: any = { id = m.id, name = m.name }
			local t = o and a.byId[o.target]
			if t then
				row.kind, row.target, row.tname = o.kind, t.id, t.name
				row.d = math.floor(actions.dist(f, t) + 0.5)
				row.range = if o.kind == "KnockOut" then data.reach else actions.range(f.weapon)
				row.los = sight.clear(a.field, f.mover.x, f.mover.z, t.mover.x, t.mover.z)
				row.bonus = if o.kind == "Attack" and ambush.open(a, t) then 20 else 0
				row.ready = o.ready == true
			end
			table.insert(rows, row)
		end
		return {
			mode = if plan then plan.mode else "ready",
			live = plan ~= nil and plan.live,
			count = if plan then ambush.count(plan) else 0,
			rows = rows,
			targets = targets,
		}
	end
	st.extra.sheets.providers.ambush = planSheet
	st.commands.Ambush = function(cmd: any, out: { any }): (boolean, string?)
		local op, ok, why = cmd.op, true, nil :: string?
		if op == "assign" then
			ok, why = ambush.assign(a, member(cmd.member), cmd.target and a.byId[cmd.target], cmd.kind or "")
		elseif op == "remove" then
			ambush.unassign(a, cmd.member or "")
		elseif op == "mode" then
			local plan = ambush.plan(a)
			if not ambush.MODES[cmd.kind or ""] then
				ok, why = false, "Unknown trigger"
			else
				plan.mode = cmd.kind
			end
		elseif op == "launch" then
			ok, why = ambush.launch(a)
			if ok then
				for id in s.plan.orders do
					local m = p.byId[id]
					m.holding = true
					if id == p.controlled then
						orders.clear(m.queue)
						p.steerX, p.steerZ = 0, 0
					end
				end
				table.insert(out, { type = "Sheet", kind = "ambush", body = { closed = true } })
				table.insert(out, {
					type = "Notice",
					text = if st.clock.speed == 0
						then "Ambush set. Resume to begin."
						else "Moving into position",
				})
				return true, nil
			end
		elseif op == "signal" then
			if st.clock.speed == 0 then
				return false, "Resume time first"
			end
			return ambush.signal(a)
		elseif op == "cancel" then
			ambush.cancel(a)
		else
			return false, "Unknown ambush step"
		end
		if ok then
			table.insert(out, { type = "Sheet", kind = "ambush", body = planSheet() })
		end
		return ok, why
	end

	local ticks = 0
	table.insert(st.hooks, function(dt: number, out: { any })
		ticks += 1
		local plan = s.plan
		stealth.step(a, dt)
		if plan and not s.plan then
			s.team = ambush.count(plan) > 1
		end
		if ticks % 5 == 0 then
			stealth.track(a, pay)
		end
		if ticks % 50 == 0 then
			stealth.refresh(st)
		end
		for _, e in s.out do
			local f, t = a.byId[e.id], e.target and a.byId[e.target]
			if e.type == "KnockedOut" and f and t then
				contracts.emit(st, { kind = "fatigue.spend", who = f.id, amount = data.knockout.fatigue })
				pay("stealth.knockout", f, t, if s.team then true else nil)
			elseif e.type == "Opener" and f and t then
				pay("stealth.opener", f, t)
			elseif e.type == "Distracted" and f then
				contracts.emit(st, { kind = "stealth.distracted", who = f.id, assisted = s.plan ~= nil })
			end
			local text = if e.type == "AmbushCancelled" then e.reason else WORDS[e.type]
			if text then
				table.insert(out, { type = "Notice", text = text })
			end
		end
		table.clear(s.out)
		if s.team then
			local busy = false
			for _, m in p.members do
				busy = busy or a.byId[m.id].act ~= nil
			end
			s.team = if busy then true else nil
		end
	end)

	local view = st.snapshotParts.stealth
	st.snapshotParts.stealth = function()
		local v = view()
		local f = leader()
		local kind, prompt = context(f)
		v.act = kind
		if prompt then
			v.prompt = prompt
		end
		local tx, tz = math.floor(f.mover.x), math.floor(f.mover.z)
		if a.field.cover and a.field.cover(tx, tz) then
			v.light = "Soft cover"
		elseif a.field.dark and sight.lit(a.field, f.mover.x, f.mover.z) then
			v.light = "In light"
		end
		if s.level > 0 then
			while #v.cones > 2 do
				table.remove(v.cones)
			end
		end
		local held = {}
		for _, m in p.members do
			local c = a.byId[m.id]
			local t = c.carrying and a.byId[c.carrying]
			if t then
				held[m.id] = { name = t.name, left = math.ceil(t.ko or 0) }
			end
		end
		v.carry = if next(held) then held else nil
		v.distract = if s.distractCd > 0 then math.ceil(s.distractCd) else nil
		if s.ring then
			v.ring = { x = s.ring.x, z = s.ring.z, r = s.ring.r }
		end
		local anyKo, anyUp, anyDown = false, false, false
		for _, t in a.list do
			if t.side == "foe" and actions.dist(f, t) <= data.approach then
				anyUp = anyUp or (actions.canTarget(f, t) and not t.hidden)
				anyKo = anyKo or knockout.valid(t) == nil
				anyDown = anyDown or (t.state == "ko" and not t.carriedBy)
			end
		end
		v.canKo, v.canLift, v.foes = anyKo or nil, anyDown or nil, anyUp or nil
		if s.plan then
			local lines, ready = {}, 0
			for id, o in s.plan.orders do
				table.insert(lines, { id = id, target = o.target, kind = o.kind })
				if o.ready then
					ready += 1
				end
			end
			v.plan = { mode = s.plan.mode, live = s.plan.live, lines = lines, ready = ready }
		end
		return v
	end
	return s
end

return stealth
