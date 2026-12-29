--!strict
-- Connects companion autonomy to a play state (B139, B140, spec 3.23, D65).

local d = require("../data/autonomy")
local ai = require("../sim/ai/autonomy")
local routine = require("../sim/work/routine")
local inventory = require("../sim/inventory")
local serialize = require("../save/serialize")
local codec = require("../save/codec")
local clock = require("../sim/time")
local valewood = require("../sim/valewood")
local contracts = require("./contracts")

local autonomy = {}

function autonomy.install(st: any): any
	local p, w, a, ui = st.party, st.extra.world, st.extra.combat, st.extra.sheets
	local cfg: { [string]: any } = {}
	local api: any = { cfg = cfg }
	st.extra.autonomy = api

	function api.get(id: string): any
		local c = cfg[id]
		if not c then
			local f = a.byId[id]
			c = { preset = d.fromStance[f.stance] or d.DEFAULT, rules = {} }
			cfg[id] = c
			f.stance = "Balanced"
		end
		return c
	end
	for id, c in w.base.party.auto or {} do
		if p.byId[id] then
			local rules = {}
			for _, r in c.rules do
				if d.rule[r] then
					table.insert(rules, r)
				end
			end
			cfg[id] = {
				preset = if d.preset[c.preset] then c.preset else d.DEFAULT,
				rules = rules,
				work = c.work and table.clone(c.work),
				day = if routine.validDay(c.day) then c.day else nil,
				on = c.on,
			}
			a.byId[id].stance = "Balanced"
		end
	end
	for _, m in p.members do
		api.get(m.id)
	end
	table.insert(w.writers, function(out: any)
		local s = {}
		for _, m in p.members do
			local c = cfg[m.id]
			if c and (c.preset ~= d.DEFAULT or #c.rules > 0 or c.work or c.day or c.on) then
				s[m.id] = codec.copy(c)
			end
		end
		out.party.auto = if next(s) then s else nil
	end)

	a.behave = function(f: any, leader: any, dt: number): boolean
		if f.autoSneak then
			-- Auto-sneaking ends when the fight starts.
			f.autoSneak, f.mover.sneaking = nil, false
		end
		return ai.step(a, f, leader, api.get(f.id), dt)
	end
	a.heal = function(f: any, t: any, apply: boolean): boolean
		local custom = contracts.call(st, "survival", "fieldHeal", nil, f.id, t.id, apply)
		if custom ~= nil then
			return custom == true
		end
		local inv = w.inventories[f.id]
		if not inv or inventory.count(inv, d.heal.item) < 1 then
			return false
		end
		local total = 0
		for _, m in p.members do
			total += inventory.count(w.inventories[m.id], d.heal.item)
		end
		if total <= 1 and t.hp / t.maxHp > d.heal.last then
			return false
		end
		if apply then
			for i, s in inv.items do
				if s.def == d.heal.item then
					inventory.remove(inv, i, 1)
					break
				end
			end
			t.hp = math.min(t.maxHp, t.hp + t.maxHp * d.heal.share)
			serialize.applyLoad(st)
			st.extra.goodsDirty = true
			table.insert(a.out, {
				type = "Notice",
				id = f.id,
				text = f.name .. " bandages " .. (if f == t then "up" else t.name),
			})
		end
		return true
	end

	-- Settlement side. B141 registers the "jobs" provider.
	function api.inSettlement(m: any): boolean
		local l = st.extra.authored and valewood.locationAt(m.mover.x, m.mover.z)
		return l and table.find(l.tags, "place.settlement") ~= nil or false
	end
	function api.plan(id: string): (string?, string?)
		local m, c = p.byId[id], cfg[id]
		if not m or not c or not c.on or p.controlled == id or a.active or not api.inSettlement(m) then
			return nil, nil
		end
		local hour = clock.calendar(st.clock.elapsed).hour
		return routine.choose(c.work or routine.defaults(), c.day or routine.DAY, hour, function(job)
			return contracts.call(st, "jobs", "available", false, id, job) == true
		end)
	end

	local function sheet(id: string?): any
		local m = id and p.byId[id]
		if not m then
			m = p.members[1]
			for _, o in p.members do
				if o.id ~= p.controlled then
					m = o
					break
				end
			end
		end
		local c = api.get(m.id)
		return {
			id = m.id,
			name = m.name,
			preset = c.preset,
			rules = table.clone(c.rules),
			work = table.clone(c.work or routine.defaults()),
			day = c.day or routine.DAY,
			on = c.on == true,
			live = contracts.has(st, "jobs"),
		}
	end
	ui.providers.behavior = sheet

	st.commands.Behavior = function(cmd: any, out: { any }): (boolean, string?)
		if not p.byId[cmd.member] then
			return false, "No such party member"
		end
		local c, op, val, slot = api.get(cmd.member), cmd.op, cmd.value, cmd.slot
		if op == "preset" and d.preset[val] then
			c.preset = val
		elseif op == "rule" and slot and slot <= d.MAX_RULES and (val == nil or d.rule[val]) then
			local other = c.rules[3 - slot]
			if val and other == val then
				return false, "That rule is already set"
			end
			local r = { c.rules[1], c.rules[2] }
			r[slot] = val
			c.rules = {}
			for i = 1, 2 do
				if r[i] then
					table.insert(c.rules, r[i])
				end
			end
		elseif op == "work" and d.job[val] then
			c.work = c.work or routine.defaults()
			routine.cycle(c.work, val)
		elseif op == "block" and slot then
			c.day = routine.cycleBlock(c.day or routine.DAY, slot)
		elseif op == "schedule" and d.schedule[val] then
			c.day = d.schedule[val].day
		elseif op == "on" then
			c.on = if c.on then nil else true
		else
			return false, "Unknown setting"
		end
		table.insert(out, { type = "Sheet", kind = "behavior", body = sheet(cmd.member) })
		return true, nil
	end

	local status = ui.providers.status
	ui.providers.status = function(id: string?)
		local s = status(id)
		s.stance = api.get(s.id).preset
		return s
	end
	st.commands.SetStance = function(cmd: any): (boolean, string?)
		local preset = d.fromStance[cmd.stance]
		if not preset then
			return false, "Unknown stance"
		end
		for _, m in p.members do
			if cmd.member == "all" or cmd.member == m.id then
				api.get(m.id).preset = preset
			end
		end
		return true, nil
	end
	-- A direct sneak order for one member wins over the preset.
	local setSneak = st.commands.SetSneak
	st.commands.SetSneak = function(cmd: any, out: { any }): (boolean, string?)
		local f = a.byId[cmd.member]
		if f then
			f.autoSneak = nil
		end
		return setSneak(cmd, out)
	end

	local ticks = 0
	table.insert(st.hooks, function(dt: number)
		ticks += 1
		for id in cfg do
			if not p.byId[id] then
				cfg[id] = nil
			end
		end
		for _, m in p.members do
			local f = a.byId[m.id]
			if f.healCd then
				f.healCd -= dt
			end
			if f.act and f.act.kind == "strike" and f.act.target then
				f.aim = f.act.target
			elseif not a.active then
				f.aim = nil
			end
			if ticks % 5 == 0 or (a.active and f.autoSneak) then
				local free = m.id ~= p.controlled
				local want = free
					and not a.active
					and f.state == "up"
					and not ui.own[m.id]
					and api.get(m.id).preset == "Stealthy"
					and ai.shouldSneak(a, f)
				if want and not m.mover.sneaking then
					m.mover.sneaking, m.mover.sprinting, f.autoSneak = true, false, true
				elseif f.autoSneak and not want then
					f.autoSneak = nil
					local l = p.controlled and p.byId[p.controlled]
					m.mover.sneaking = free and not a.active and l ~= nil and l.mover.sneaking == true
				end
				if contracts.has(st, "jobs", "run") then
					local mode, job = api.plan(m.id)
					contracts.call(st, "jobs", "run", nil, m.id, mode, job)
				end
			end
		end
	end)
	return api
end

return autonomy
