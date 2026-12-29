--!strict
-- Connects combat, AI and detection to a saved play state (B037).

local tune = require("../core/tune")
local tuning = require("../data/tuning")
local creatures = require("../data/creatures")
local stats = require("../system/stats")
local clock = require("../sim/time")
local movement = require("../sim/movement")
local orders = require("../sim/orders")
local inventory = require("../sim/inventory")
local tiers = require("../sim/tiers")
local actions = require("../sim/combat/actions")
local encounter = require("../sim/combat/encounter")
local status = require("../sim/combat/status")
local sight = require("../sim/stealth/sight")
local separation = require("../sim/separation")
local notice = require("../sim/stealth/notice")
local targeting = require("../sim/ai/targeting")
local companion = require("../sim/ai/companion")
local enemy = require("../sim/ai/enemy")
local serialize = require("../save/serialize")

local combat = {}
local function n(k: string): number
	return tune.number(tuning, k)
end
local function r(v: number): number
	return math.floor(v * 100 + 0.5) / 100
end

local HOUND, CUTTER = "creature.greyroot_hound", "tpl.npc.barkcutter"
combat.TEST_FIGHTS = {
	guard = { CUTTER },
	pair = { CUTTER, CUTTER },
	lone = { "creature.greyroot_hound_weak" },
	hounds = { HOUND, HOUND, HOUND, HOUND },
	cutters = { CUTTER, CUTTER, CUTTER, CUTTER },
	mossbell = { "creature.mossbell", HOUND, HOUND },
} :: { [string]: { string } }

local function leaderOf(st: any): any
	local p = st.party
	return if p.controlled then p.byId[p.controlled] else p.members[1]
end

local function takeArrow(inv: any)
	for i, s in inv.items do
		if s.def == "item.arrow" then
			inventory.remove(inv, i, 1)
			return
		end
	end
end

-- A walkable point near (x, z).
local function spot(terrain: movement.Terrain, x: number, z: number): (number?, number?)
	for ring = 0, 6 do
		for dx = -ring, ring do
			for dz = -ring, ring do
				if
					math.max(math.abs(dx), math.abs(dz)) == ring
					and movement.walkable(terrain, x + dx, z + dz)
				then
					return x + dx, z + dz
				end
			end
		end
	end
	return nil, nil
end

function combat.addFoe(st: any, id: string, def: string, x: number, z: number, opts: any?): any
	local f = encounter.foe(id, def, x, z, opts)
	f.bow = opts and opts.bow == true
	encounter.add(st.extra.combat, f)
	return f
end

function combat.assignTiers(st: any)
	local a = st.extra.combat
	local list = {}
	for _, f in a.list do
		local best, cells = math.huge, math.huge
		local cx, cz = math.floor(f.mover.x / 32), math.floor(f.mover.z / 32)
		for _, m in st.party.members do
			best = math.min(best, movement.distance(f.mover.x, f.mover.z, m.mover.x, m.mover.z))
			cells = math.min(
				cells,
				math.max(math.abs(cx - math.floor(m.mover.x / 32)), math.abs(cz - math.floor(m.mover.z / 32)))
			)
		end
		local fighting = f.meter ~= nil and f.state == "up" and notice.alert(f.meter)
		table.insert(list, {
			id = f.id,
			rank = if f.side == "party"
				then tiers.RANK.party
				elseif fighting then tiers.RANK.engaged
				else tiers.RANK.ambient,
			dist = best,
			cellDist = cells,
			pinned = f.side == "party" or fighting,
		})
	end
	local out = tiers.assign(list)
	for _, f in a.list do
		f.tier = out[f.id]
	end
end

local function refresh(st: any)
	local a, w = st.extra.combat, st.extra.world
	for _, m in st.party.members do
		local f = a.byId[m.id]
		if not f.act then
			encounter.equip(f, w.inventories[m.id])
		end
	end
end

local function spendArrows(st: any)
	local a, w = st.extra.combat, st.extra.world
	for _, m in st.party.members do
		local f = a.byId[m.id]
		while f.fired > 0 do
			f.fired -= 1
			takeArrow(w.inventories[m.id])
			a.spent[m.id] = (a.spent[m.id] or 0) + 1
			st.extra.goodsDirty = true
		end
	end
end

combat.refresh = refresh

-- Half of fired arrows, rounded down, come back after the fight.
local function recoverArrows(st: any)
	local a, w = st.extra.combat, st.extra.world
	for id, spent in a.spent do
		local back = math.floor(spent / 2)
		if back > 0 and w.inventories[id] then
			inventory.add(w.inventories[id], { def = "item.arrow", qty = back })
		end
	end
	a.spent = {}
	st.extra.goodsDirty = true
end

local function clearFoes(a: any)
	for i = #a.list, 1, -1 do
		local f = a.list[i]
		if f.side == "foe" and not f.crowd and not f.keep then
			encounter.remove(a, f.id)
		end
	end
end

function combat.install(st: any, shelterX: number, shelterZ: number)
	local p, w = st.party, st.extra.world
	local field = sight.field(function(tx, tz)
		return p.terrain(tx, tz) == "BLOCKED_OBSTACLE"
	end)
	local a = encounter.new(p.terrain, p.pather, field, w.streams.combat)
	st.extra.combat = a
	a.shelterX, a.shelterZ = shelterX, shelterZ
	a.packs, a.spent = {}, {}
	local taken = w.base.header.settings.rules["rule.damage_taken"]
	a.taken = if type(taken) == "number" then taken else 1
	local saved = w.base.party.combat or {}
	local stances = w.base.party.stances or {}

	local function enlist(m: any)
		local c = w.base.characters[m.id] or {}
		local block = stats.effective(c.stats or stats.base())
		local f = actions.fighter(m.id, "party", m.mover, block, creatures.weapons.unarmed)
		f.name = m.name
		f.shape = "person"
		m.mover.agiMult = stats.moveMult(block)
		w.inventories[m.id].capacity = inventory.capacity(stats.kOf(block, "STR"))
		if c.cond then
			f.hp = math.clamp(c.cond.hp or f.maxHp, 0, f.maxHp)
			f.fatigue = c.cond.fat or 0
			if f.hp <= 0 then
				f.state = "down"
			end
		end
		f.wounded = c.wound ~= nil
		if companion.validStance(stances[m.id] or "") then
			f.stance = stances[m.id]
		end
		encounter.add(a, f)
		return f
	end
	for _, m in p.members do
		enlist(m)
	end
	-- Later systems add members through this (B075).
	a.enlist = function(m: any): any
		local f = enlist(m)
		serialize.applyLoad(st)
		refresh(st)
		combat.assignTiers(st)
		return f
	end
	serialize.applyLoad(st)
	refresh(st)

	for _, rec in saved.foes or {} do
		if creatures.foes[rec.def] then
			local f = combat.addFoe(
				st,
				rec.id,
				rec.def,
				rec.home[1],
				rec.home[2],
				{ bow = rec.bow, group = rec.group }
			)
			f.keep = rec.keep
			f.mover.x, f.mover.z = rec.pos[1], rec.pos[2]
			f.hp = rec.hp
			f.homeFx, f.homeFz = rec.face and rec.face[1], rec.face and rec.face[2]
			if f.homeFx then
				f.mover.facingX, f.mover.facingZ = f.homeFx, f.homeFz
			end
			if rec.state ~= "up" then
				actions.fall(f, rec.state)
			end
		end
	end
	for _, rec in (w.base.stealth and w.base.stealth.watchers) or {} do
		local f = a.byId[rec.obs]
		if f and f.meter then
			f.meter.value, f.meter.state, f.meter.timer = rec.meter, rec.st, rec.t or 0
			f.meter.x, f.meter.z = rec.last[1], rec.last[2]
			f.focus = rec.tgt
		end
	end
	for id, rec in saved.fighters or {} do
		local f = a.byId[id]
		if f then
			f.cooldown, f.heavyCd, f.dodgeCd = rec.cd or 0, rec.heavy or 0, rec.dodge or 0
			for s, left in rec.status or {} do
				if status.DEFS[s] then
					f.status.active[s] = left
				end
			end
		end
	end
	for _, f in a.list do
		if f.side == "foe" then
			f.cooldown = math.max(f.cooldown, n("reload_attack_delay"))
		end
	end
	a.active = saved.active == true
	a.beatenAtStart = saved.beaten or 0
	p.inCombat = a.active
	for id, pos in saved.packs or {} do
		if w.inventories[id] then
			a.packs[id] = { x = pos[1], z = pos[2] }
		end
	end
	combat.assignTiers(st)

	table.insert(w.writers, function(out: any)
		local foes, fighters, watchers, st2, packs = {}, {}, {}, {}, {}
		for _, f in a.list do
			if f.crowd then
				continue
			end
			if f.side == "party" then
				local c = out.characters[f.id]
				c.cond = c.cond or {}
				c.cond.hp, c.cond.fat = r(f.hp), r(f.fatigue)
				c.stats = c.stats or table.clone(f.stats)
				c.wound = if f.wounded then "serious" else nil
				if f.stance ~= "Balanced" then
					st2[f.id] = f.stance
				end
			else
				table.insert(foes, {
					id = f.id,
					def = f.def,
					pos = { r(f.mover.x), r(f.mover.z) },
					home = { r(f.homeX), r(f.homeZ) },
					face = if f.homeFx then { r(f.homeFx), r(f.homeFz) } else nil,
					hp = r(f.hp),
					state = f.state,
					bow = if f.bow then true else nil,
					group = f.group,
					keep = f.keep,
				})
				if f.state == "up" and f.meter.value > 0 then
					table.insert(watchers, {
						obs = f.id,
						tgt = f.focus,
						meter = r(f.meter.value),
						st = f.meter.state,
						last = { r(f.meter.x), r(f.meter.z) },
						t = r(f.meter.timer),
					})
				end
			end
			if a.active and f.state == "up" then
				local s = {}
				for k, v in f.status.active do
					s[k] = r(v)
				end
				fighters[f.id] =
					{ cd = r(f.cooldown), heavy = r(f.heavyCd), dodge = r(f.dodgeCd), status = s }
			end
		end
		for id, pos in a.packs do
			packs[id] = { r(pos.x), r(pos.z) }
		end
		out.party.stances = if next(st2) then st2 else nil
		out.party.combat = if #foes > 0
				or next(packs)
				or a.active
			then {
				active = a.active,
				beaten = a.beatenAtStart,
				foes = foes,
				fighters = fighters,
				packs = packs,
			}
			else nil
		local s = out.stealth or {}
		s.watchers = if #watchers > 0 then watchers else nil
		out.stealth = s
	end)

	-- Orders.
	local function nearestFoe(f: any): any
		return targeting.nearest(a, f, f.mover.x, f.mover.z, 24)
	end
	local function nearestDown(f: any): any
		local best, d = nil, math.huge
		for _, o in a.list do
			if o.side == "party" and o.state == "down" and actions.dist(f, o) < d then
				best, d = o, actions.dist(f, o)
			end
		end
		return best
	end
	p.checkOrder = function(m: any, kind: string, target: string?): string?
		local f = a.byId[m.id]
		local t = target and a.byId[target]
		if kind == "Attack" then
			if not (if target then actions.canTarget(f, t) else nearestFoe(f) ~= nil) then
				return "No enemy to attack"
			end
		elseif kind == "Revive" then
			if
				not (
					if target
						then t ~= nil and t.side == "party" and t.state == "down"
						else nearestDown(f) ~= nil
				)
			then
				return "Nobody needs reviving"
			end
		end
		return nil
	end
	p.handlers.Attack = function(_p: any, m: any, o: any, dt: number): string
		local f = a.byId[m.id]
		if not o.started then
			local t = if o.target then a.byId[o.target] else nearestFoe(f)
			if not actions.canTarget(f, t) then
				return "invalid"
			end
			o.target, o.started = t.id, true
		end
		local t = a.byId[o.target]
		if not actions.canTarget(f, t) then
			return "done"
		end
		companion.engage(a, f, t, dt, true)
		return "running"
	end
	p.handlers.Revive = function(_p: any, m: any, o: any, dt: number): string
		local f = a.byId[m.id]
		if not o.started then
			local t = if o.target then a.byId[o.target] else nearestDown(f)
			if not t or t.state ~= "down" then
				return "invalid"
			end
			o.target, o.started = t.id, true
		end
		local t = a.byId[o.target]
		if not t or t.state ~= "down" then
			return "done"
		end
		companion.reviveAlly(a, f, t, dt)
		return "running"
	end
	p.handlers.Retreat = function(_p: any, m: any, o: any, dt: number): string
		local f = a.byId[m.id]
		if not o.started then
			o.started = true
			f.blocking = false
			local t = nearestFoe(f)
			if not t then
				return "done"
			end
			local d = math.max(actions.dist(f, t), 0.1)
			local ux, uz = (m.mover.x - t.mover.x) / d, (m.mover.z - t.mover.z) / d
			if d <= 0.1 then
				ux, uz = -m.mover.facingX, -m.mover.facingZ
			end
			local dist = n("retreat_distance")
			local x, z = spot(p.terrain, m.mover.x + ux * dist, m.mover.z + uz * dist)
			if not x or not z then
				return "invalid"
			end
			o.x, o.z = x, z
		end
		if movement.distance(m.mover.x, m.mover.z, o.x, o.z) < 0.5 then
			m.holding = true
			return "done"
		end
		targeting.moveTo(a, f, o.x, o.z, dt)
		m.stuck = if m.mover.moving then 0 else m.stuck + dt
		return if m.stuck > 5 then "invalid" else "running"
	end

	p.override = function(m: any, o: any, dt: number): boolean
		local f = a.byId[m.id]
		if f.state ~= "up" or f.status.active["status.stunned"] then
			m.mover.moving = false
			return true
		end
		if m.id == p.controlled then
			if f.act then
				if f.act.kind == "revive" and (p.steerX ~= 0 or p.steerZ ~= 0) then
					f.act = nil
					return false
				end
				m.mover.moving = false
				return true
			end
			return false
		end
		if f.act then
			m.mover.moving = false
			return true
		end
		if not a.active then
			return false
		end
		local leader = a.byId[leaderOf(st).id]
		if o then
			-- A member under attack while travelling defends itself, then resumes.
			local by = f.lastHitBy and a.byId[f.lastHitBy]
			if
				(o.kind == "Move" or o.kind == "Follow")
				and f.stance ~= "Passive"
				and actions.canTarget(f, by)
				and by.meter
				and notice.alert(by.meter)
				and actions.dist(f, by) <= n("chase_leash")
			then
				o.started = false
				companion.engage(a, f, by, dt, true)
				return true
			end
			return false
		end
		if a.behave then
			return a.behave(f, leader, dt)
		end
		return companion.step(a, f, leader, dt)
	end

	-- Commands.
	local function controlled(): (any, string?)
		if st.clock.speed == 0 then
			return nil, "Resume time first"
		end
		local f = p.controlled and a.byId[p.controlled]
		if not f then
			return nil, "Take direct control first"
		elseif f.state ~= "up" then
			return nil, "Downed. Switch to another member."
		end
		return f, nil
	end
	st.commands.Attack = function(cmd: any): (boolean, string?)
		local f, why = controlled()
		if not f then
			return false, why
		end
		refresh(st)
		local t = targeting.assist(a, f, n("assist_arc"))
		local ok, err = actions.strike(a, f, t, cmd.heavy == true, true)
		spendArrows(st)
		if not ok and err == "Not ready" then
			return true, nil -- presses during cooldown are ignored quietly
		end
		return ok, err
	end
	st.commands.Dodge = function(cmd: any): (boolean, string?)
		local f, why = controlled()
		if not f then
			return false, why
		end
		return actions.dodge(a, f, cmd.dx, cmd.dz)
	end
	st.commands.Block = function(cmd: any): (boolean, string?)
		local f = p.controlled and a.byId[p.controlled]
		if not f then
			return true, nil
		end
		f.blocking = cmd.on and f.state == "up" and f.act == nil
		if f.blocking then
			local t = targeting.nearest(a, f, f.mover.x, f.mover.z, 12)
			if t then
				actions.face(f, t.mover.x, t.mover.z)
			end
		end
		return true, nil
	end
	st.commands.SetStance = function(cmd: any): (boolean, string?)
		if not companion.validStance(cmd.stance) then
			return false, "Unknown stance"
		end
		for _, m in p.members do
			if cmd.member == "all" or cmd.member == m.id then
				a.byId[m.id].stance = cmd.stance
				a.byId[m.id].blocking = false
			end
		end
		return true, nil
	end
	local setControl = st.commands.SetControl
	st.commands.SetControl = function(cmd: any, out: { any }): (boolean, string?)
		local old = p.controlled and a.byId[p.controlled]
		if old and cmd.member ~= old.id then
			old.blocking = false
		end
		return setControl(cmd, out)
	end

	local function packNear(f: any): string?
		for id, pos in a.packs do
			if movement.distance(f.mover.x, f.mover.z, pos.x, pos.z) <= n("interact_range") then
				return id
			end
		end
		return nil
	end
	local interact = st.commands.Interact
	st.commands.Interact = function(cmd: any, out: { any }): (boolean, string?)
		local f = a.byId[leaderOf(st).id]
		if st.clock.speed ~= 0 then
			if f.state ~= "up" then
				return false, "Downed. Switch to another member."
			end
			local ally = nearestDown(f)
			if ally and actions.dist(f, ally) <= 1.6 then
				return actions.revive(f, ally), "Can't revive now"
			end
			local id = packNear(f)
			if id and not a.active then
				local pack = w.inventories[id]
				for i = #pack.items, 1, -1 do
					inventory.transfer(pack, w.inventories[f.id], i, pack.items[i].qty)
				end
				local left = #pack.items
				if left == 0 then
					w.inventories[id], a.packs[id] = nil, nil
				end
				serialize.applyLoad(st)
				st.extra.goodsDirty = true
				table.insert(out, {
					type = "Notice",
					text = if left == 0 then "Recovered your pack" else "Too heavy to take everything",
				})
				return true, nil
			end
			if a.active then
				return false, "Not during combat"
			end
		end
		if interact then
			return interact(cmd, out)
		end
		return false, "Nothing nearby"
	end

	-- Test builds only: set up S4 fights and the rig stress crowd.
	st.commands.TestFight = function(cmd: any, out: { any }): (boolean, string?)
		if not tune.boolean(tuning, "test_build") then
			return false, "Not available"
		end
		local function say(text: string)
			table.insert(out, { type = "Notice", text = text })
		end
		local l = a.byId[leaderOf(st).id]
		if cmd.kind == "heal" then
			for _, f in a.list do
				if f.side == "party" then
					actions.wake(f, 1)
					f.fatigue, f.wounded = 0, false
				end
			end
			say("Party healed")
			return true, nil
		elseif cmd.kind == "down" then
			for _, f in a.list do
				if f.side == "party" and f ~= l and f.state == "up" then
					actions.hurt(a, f, f.hp + f.absorb)
					return true, nil
				end
			end
			return false, "Nobody left to down"
		elseif cmd.kind == "wipe" then
			for _, f in a.list do
				if f.side == "party" and f.state == "up" then
					actions.hurt(a, f, f.hp + f.absorb)
				end
			end
			return true, nil
		elseif cmd.kind == "crowd" then
			local had = false
			for i = #a.list, 1, -1 do
				if a.list[i].crowd then
					had = true
					encounter.remove(a, a.list[i].id)
				end
			end
			if had then
				say("Stress crowd removed")
				return true, nil
			end
			local cx, cz = math.floor(l.mover.x / 32), math.floor(l.mover.z / 32)
			for i = 1, 60 do
				-- Half nearby and half two cells away, to fill both tiers.
				local far = i > 30
				local x = if far then (cx + 2) * 32 + 2 + (i % 6) * 4 else l.mover.x + (i % 6) * 3 - 8
				local z = if far
					then cz * 32 + 2 + math.floor((i - 31) / 6) * 5
					else l.mover.z + math.floor(i / 6) * 3 - 8
				local sx, sz = spot(p.terrain, x, z)
				if sx and sz then
					local f = combat.addFoe(st, "c" .. i, "creature.hearth_sheep", sx, sz)
					f.crowd = true
				end
			end
			combat.assignTiers(st)
			say("Stress crowd added")
			return true, nil
		end
		local group = combat.TEST_FIGHTS[cmd.kind]
		if not group then
			return false, "Unknown fight"
		elseif a.active then
			return false, "Finish this fight first"
		end
		clearFoes(a)
		for i, m in p.members do
			local inv = w.inventories[m.id]
			local armed = false
			for _, s in inv.items do
				armed = armed or creatures.weapons[s.def] ~= nil
			end
			if not armed then
				if i == 3 then
					inventory.add(inv, { def = "item.simple_bow", qty = 1 })
					inventory.add(inv, { def = "item.arrow", qty = 30 })
				else
					inventory.add(inv, { def = "item.stone_knife", qty = 1 })
					if i == 2 then
						inventory.add(inv, { def = "item.wooden_shield", qty = 1 })
					end
				end
			end
		end
		st.extra.goodsDirty = true
		serialize.applyLoad(st)
		refresh(st)
		local picks = encounter.choose(group, encounter.budget(#p.members))
		-- Place the group ahead, facing away, so the approach can be watched.
		local fx, fz = l.mover.facingX, l.mover.facingZ
		local base = math.atan2(fz, fx)
		local cx, cz = nil, nil
		for k = 0, 7 do
			local ang = base + k * math.pi / 4
			local x, z = l.mover.x + math.cos(ang) * 11, l.mover.z + math.sin(ang) * 11
			if
				movement.walkable(p.terrain, x, z)
				and movement.lineClear(p.terrain, l.mover.x, l.mover.z, x, z)
			then
				cx, cz, fx, fz = x, z, math.cos(ang), math.sin(ang)
				break
			end
		end
		if not cx or not cz then
			return false, "No open ground nearby"
		end
		for i, def in picks do
			local side = (i - (#picks + 1) / 2) * 1.8
			local x, z = spot(p.terrain, cx - fz * side, cz + fx * side)
			w.nextId += 1
			local f = combat.addFoe(
				st,
				"e" .. w.nextId,
				def,
				x or cx,
				z or cz,
				{ bow = def == CUTTER and i % 3 == 0 }
			)
			f.homeFx, f.homeFz = fx, fz
			f.mover.facingX, f.mover.facingZ = fx, fz
		end
		combat.assignTiers(st)
		say(string.format("%d %s ahead", #picks, if #picks == 1 then "enemy" else "enemies"))
		return true, nil
	end

	local function wipe()
		local l = p.members[1]
		local id = "pack" .. w.nextId
		w.nextId += 1
		local pack = inventory.new(w.id, id)
		for _, m in p.members do
			encounter.dropPack(w.inventories[m.id], pack)
		end
		if #pack.items > 0 then
			w.inventories[id] = pack
			a.packs[id] = { x = l.mover.x, z = l.mover.z }
		end
		for i, m in p.members do
			local x, z = spot(p.terrain, a.shelterX - (i - 1), a.shelterZ)
			m.mover.x, m.mover.z = x or a.shelterX, z or a.shelterZ
			movement.stop(m.mover)
			orders.clear(m.queue)
			m.holding = false
		end
		p.steerX, p.steerZ = 0, 0
	end

	local WORDS = {
		Downed = " is down",
		Revived = " is back up",
		Surrendered = " surrendered",
		Defeated = " was defeated",
	}
	table.insert(st.hooks, function(dt: number, out: { any })
		if a.tick % 10 == 0 then
			field.dark = clock.calendar(st.clock.elapsed).phase == "Night"
			combat.assignTiers(st)
			refresh(st)
		end
		encounter.step(a, dt)
		separation.apply(a)
		spendArrows(st)
		for _, e in a.out do
			local f = a.byId[e.id]
			if WORDS[e.type] and f then
				table.insert(out, { type = "Notice", text = f.name .. WORDS[e.type] })
			elseif f then
				table.insert(out, e)
			end
		end
		table.clear(a.out)
		local change = encounter.update(a)
		p.inCombat = a.active
		if change == "start" then
			clock.forceNormal(st.clock)
			table.insert(out, { type = "Notice", text = "Combat!" })
			table.insert(out, { type = "CombatStart" })
		elseif change then
			if change == "wipe" then
				wipe()
				combat.assignTiers(st)
			end
			recoverArrows(st)
			serialize.applyLoad(st)
			refresh(st)
			table.insert(out, {
				type = "Notice",
				text = if change == "wipe" then "The party fell and woke at shelter" else "Combat over",
			})
			table.insert(out, { type = "CombatEnd", wipe = change == "wipe" })
		end
	end)

	st.snapshotParts.combat = function()
		local party, foes, packs = {}, {}, {}
		local full, reduced = 0, 0
		for _, f in a.list do
			if f.tier == "full" then
				full += 1
			elseif f.tier == "reduced" then
				reduced += 1
			end
			local act = f.act
			local row: any = {
				id = f.id,
				hp = math.ceil(f.hp),
				max = f.maxHp,
				state = f.state,
				block = f.blocking or nil,
				stun = f.status.active["status.stunned"] ~= nil or nil,
				act = act and act.kind,
				prog = act and r(1 - act.left / act.total),
			}
			if f.side == "party" then
				row.stance = f.stance
				row.dodge = f.dodgeCd <= 0
				row.wounded = f.wounded or nil
				row.speed = r(movement.speed(f.mover, p.terrain))
				table.insert(party, row)
			elseif f.tier ~= "abstract" and not f.hidden then
				row.name, row.shape = f.name, f.shape
				row.x, row.z, row.fx, row.fz =
					r(f.mover.x), r(f.mover.z), r(f.mover.facingX), r(f.mover.facingZ)
				row.hostile = f.hostile
				row.far = f.tier == "reduced" or nil
				if f.ko then
					row.ko, row.carried = math.ceil(f.ko), f.carriedBy
				elseif f.spared then
					row.spared = true
				elseif a.stealth and a.stealth.calls[f.id] then
					row.call = true
				end
				if f.hostile and f.state == "up" then
					row.meter = math.floor(f.meter.value)
					row.notice = f.meter.state
					row.sight = r(sight.range(f.factor, field.dark, notice.alert(f.meter)))
				end
				if act and act.kind == "strike" then
					row.heavy, row.range, row.ranged = act.heavy, act.range, act.w.ranged
					row.ax, row.az = r(act.fx), r(act.fz)
				end
				table.insert(foes, row)
			end
		end
		for id, pos in a.packs do
			table.insert(packs, { id = id, x = r(pos.x), z = r(pos.z) })
		end
		local l = a.byId[leaderOf(st).id]
		local ally = nearestDown(l)
		local prompt = if ally and actions.dist(l, ally) <= 1.6
			then "Revive " .. ally.name
			elseif packNear(l) then "Recover pack"
			else nil
		return {
			active = a.active,
			party = party,
			foes = foes,
			packs = packs,
			prompt = prompt,
			full = full,
			reduced = reduced,
			engaged = enemy.engagedCount(a),
		}
	end
	return a
end

return combat
