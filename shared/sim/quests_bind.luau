--!strict
-- Binds the quest engine, authored people and dialogue to a live world (B072, B075, spec 3.6-3.9).

local quests = require("../system/quests")
local stats = require("../system/stats")
local data = require("../data/quests/opening")
local talkData = require("../data/dialogue/opening")
local people = require("../data/people")
local groups = require("../data/groups")
local region = require("../data/cells/region")
local proto = require("../data/proto_ui")
local codec = require("../save/codec")
local serialize = require("../save/serialize")
local contracts = require("../api/contracts")
local v = require("./valewood")
local world = require("./world")
local party = require("./party")
local inventory = require("./inventory")
local ledger = require("./ledger")
local discovery = require("./discovery")
local movement = require("./movement")
local encounter = require("./combat/encounter")
local carry = require("./stealth/carry")
local ambush = require("./stealth/ambush")
local core = require("./recruit/core")

local bind: any = {}
local DAY = 1200
local GARETH, TOREN = "npc.gareth_ashwood", "npc.toren_kestil"
bind.GARETH = GARETH
bind.defs = table.clone(data.list)
bind.talk = table.clone(talkData)

local function list(x: any): { any }
	return if type(x) == "table" then x else { x }
end

function bind.install(st: any): any
	local p, w, a, ui, ow = st.party, st.extra.world, st.extra.combat, st.extra.sheets, st.extra.overworld
	local saved = codec.copy(w.base.quests or {})
	local e = quests.new(bind.defs, saved)
	local b: any = {
		e = e,
		relics = saved.r or {},
		owed = saved.o or {},
		know = saved.k or {},
		crew = saved.c or {}, -- party members recruited here: { temp, until, kit }
		away = saved.a or {}, -- people moved from their home spot
		marks = saved.m or {},
		standing = codec.copy(w.base.factions or {}),
		calls = {},
		extra = {}, -- functions(id) -> extra root options
		out = {},
		recs = {},
		leadership = w.base.player.leadership_granted == true,
	}
	st.extra.story = b

	table.insert(w.writers, function(out: any)
		local s = codec.copy(quests.save(e))
		s.r, s.o, s.k, s.c, s.a, s.m = b.relics, b.owed, b.know, b.crew, b.away, b.marks
		out.quests = codec.copy(s)
		out.factions = codec.copy(b.standing)
		out.player.leadership_granted = b.leadership
	end)

	local function boss(): any
		return p.members[1]
	end
	local function lead(): any
		return if p.controlled then p.byId[p.controlled] else p.members[1]
	end
	local function day(): number
		return math.floor((st.clock.elapsed + 7 * 50) / DAY)
	end
	b.day, b.lead = day, lead
	local function say(text: string)
		table.insert(b.out, { type = "Notice", text = text })
	end
	b.say = say
	local function dirty()
		serialize.applyLoad(st)
		st.extra.goodsDirty = true
	end
	b.dirty = dirty

	-- Goods across the party.
	function b.count(def: string): number
		local n = 0
		for _, m in p.members do
			n += inventory.count(w.inventories[m.id], def)
		end
		return n
	end
	function b.take(def: string, n: number)
		for _, m in p.members do
			local inv = w.inventories[m.id]
			for i = #inv.items, 1, -1 do
				local s = inv.items[i]
				if n > 0 and s.def == def then
					local k = math.min(n, s.qty)
					inventory.remove(inv, i, k)
					n -= k
				end
			end
		end
		dirty()
	end
	-- Rewards that do not fit are owed and handed over later.
	function b.give(def: string, n: number)
		if not inventory.add(w.inventories[boss().id], { def = def, qty = n }) then
			b.owed[def] = (b.owed[def] or 0) + n
			say(
				"Your pack is full. "
					.. (inventory.def(def) :: any).name
					.. " will follow when there is room."
			)
		end
		dirty()
	end
	function b.purse(): any
		return w.inventories[boss().id]
	end
	function b.pay(n: number, why: string): boolean
		local ok = ledger.sink(w.ledger, b.purse(), n, why)
		dirty()
		return ok
	end
	function b.earn(n: number, why: string)
		ledger.create(w.ledger, b.purse(), n, why)
		dirty()
	end
	function b.rumor(id: string)
		local l = region.byId[id]
		if l and discovery.raise(ow.map, l.cx, l.cz, discovery.RUMORED) then
			say("Marked on your map: " .. l.name)
		end
	end
	function b.stand(f: string, n: number, why: string)
		if contracts.call(st, "society", "standing", nil, f, n, why) == nil then
			local r = b.standing[f] or {}
			r.standing = (r.standing or 0) + n
			b.standing[f] = r
		end
		say(string.format("%+d standing with the %s", n, groups.factions[f].name))
	end
	function b.relic(id: string)
		b.relics[id] = true
		e.facts["got:" .. id] = true
		say("Received: " .. data.relics[id])
	end

	local function reward(d: any)
		local r = d.reward or {}
		for _, s in r.items or {} do
			b.give(s[1], s[2])
		end
		if r.tallies then
			b.earn(r.tallies, "quest")
		end
		for _, id in r.relics or {} do
			b.relic(id)
		end
		if r.rumor then
			b.rumor(r.rumor)
		end
		for f, n in r.standing or {} do
			b.stand(f, n, d.id)
		end
		if d.giver then
			local k = b.know[d.giver] or {}
			k.p = (k.p or 0) + 2
			b.know[d.giver] = k
		end
		contracts.emit(st, { kind = "quest.completed", who = boss().id, target = d.id, title = r.title })
	end

	function b.flush()
		for _, ch in quests.drain(e) do
			local d = e.byId[ch.id]
			if ch.state == "Active" then
				say("New quest: " .. d.name)
			elseif ch.state == "Completed" then
				say("Quest complete: " .. d.name)
				reward(d)
				if ch.id == "quest.vw.asterisk" then
					b.marks.events = st.clock.elapsed
				end
				table.insert(b.out, { type = "Checkpoint" })
			end
		end
		quests.settle(e)
		if #e.out > 0 then
			b.flush()
		end
	end
	function b.fact(f: string)
		quests.fact(e, f)
		b.flush()
	end
	function b.has(f: string): boolean
		return e.facts[f] == true
	end

	-- People in the world.
	for _, def in people.list do
		local view = table.clone(def)
		if def.affinity then
			view.tags = table.clone(def.tags)
			table.insert(view.tags, "elem." .. string.sub(def.affinity, 10))
		end
		local x, z = v.spot(def.id)
		local rec: any = { def = view, x = x, z = z, met = false, points = 0, used = {} }
		b.recs[def.id] = rec
		ui.people[def.id] = rec
		if def.merchant then
			ui.merchant = rec
			ui.cash = b.marks.cash or proto.cash
			if not w.inventories.stock then
				w.inventories.stock = inventory.new(w.id, "stock")
				for _, s in proto.stock do
					inventory.add(w.inventories.stock, { def = s[1], qty = s[2] })
				end
			end
			ui.stock = w.inventories.stock
		end
	end
	function b.sync()
		table.clear(ui.order)
		for _, def in people.list do
			local rec, k = b.recs[def.id], b.know[def.id]
			rec.met, rec.points = k ~= nil, if k then k.p or 0 else 0
			local spot = b.away[def.id]
			if spot ~= "gone" and not p.byId[def.id] then
				rec.x, rec.z = v.spot(spot or def.id)
				table.insert(ui.order, rec)
			end
		end
	end
	function b.move(id: string, spot: string?)
		b.away[id] = spot
		b.sync()
	end

	-- Party membership.
	function b.join(id: string, opts: any?): (boolean, string?)
		local def, o = people.byId[id], opts or {}
		if p.byId[id] then
			return false, "Already in the party"
		elseif #p.members >= 3 then
			return false, "Your party is full"
		end
		local rec = b.recs[id]
		local c = w.base.characters[id] or { kind = "npc" }
		c.stats = c.stats or (stats.effective(stats.base(), def.alloc))
		c.job, c.affinity, c.cond, c.wound = def.jobId, c.affinity or def.affinity, nil, nil
		w.base.characters[id] = c
		local inv = inventory.new(w.id, id, inventory.capacity(0))
		w.inventories[id] = inv
		local kit = {}
		for _, s in def.kit do
			inventory.add(inv, { def = s[1], qty = s[2] })
			kit[s[1]] = s[2]
		end
		local m = party.add(p, id, def.name, rec.x, rec.z)
		m.mover.sneaking = boss().mover.sneaking
		a.enlist(m)
		b.crew[id] = { temp = o.temp, ends = o.ends, kit = kit }
		b.know[id] = b.know[id] or {}
		b.know[id].p = math.max(b.know[id].p or 0, 6)
		if not b.leadership then
			b.leadership = true
			say("Leadership 1")
			contracts.emit(st, { kind = "party.leadership", who = boss().id, amount = 1 })
		end
		contracts.emit(st, { kind = "party.joined", who = boss().id, target = id, temp = o.temp })
		say(
			def.name
				.. (
					if o.temp
						then " travels with you for now"
						elseif o.ends then " joins you for a day"
						else " joins your party"
				)
		)
		b.sync()
		dirty()
		return true, nil
	end
	-- A departing member keeps their own kit and hands everything else back.
	function b.leave(id: string, spot: string?)
		local c, f = b.crew[id], a.byId[id]
		if not c or not f then
			return
		end
		carry.release(a, f)
		if a.stealth and a.stealth.plan then
			ambush.cancel(a)
		end
		local inv = w.inventories[id]
		for k, n in c.kit do
			local left = n
			for i = #inv.items, 1, -1 do
				local s = inv.items[i]
				if left > 0 and s.def == k then
					local t = math.min(left, s.qty)
					inventory.remove(inv, i, t)
					left -= t
				end
			end
		end
		local home = b.purse()
		for i = #inv.items, 1, -1 do
			local s = inv.items[i]
			if not inventory.transfer(inv, home, i, s.qty) then
				b.owed[s.def] = (b.owed[s.def] or 0) + s.qty
			end
		end
		if inv.tallies > 0 then
			home.tallies += inv.tallies
		end
		w.inventories[id] = nil
		party.remove(p, id)
		encounter.remove(a, id)
		ui.own[id] = nil
		b.crew[id] = nil
		w.base.characters[id] = nil
		say(people.byId[id].name .. " leaves the party")
		b.move(id, spot)
		dirty()
	end

	-- Conditions and effects.
	function b.check(c: any): boolean
		if not c then
			return true
		end
		if c.has and not e.facts[c.has] or c.lacks and e.facts[c.lacks] then
			return false
		elseif c.active and e.s[c.active] ~= "Active" or c.can and not quests.canTake(e, c.can) then
			return false
		elseif c.relic and not b.relics[c.relic] or c.party and not p.byId[c.party] then
			return false
		elseif c.hasItem and not inventory.def(c.hasItem) then
			return false
		end
		if c.either then
			local any = false
			for _, f in c.either do
				any = any or e.facts[f] == true
			end
			if not any then
				return false
			end
		end
		for k, n in c.items or {} do
			if b.count(k) < n then
				return false
			end
		end
		return true
	end
	function b.apply(x: any, id: string)
		if not x then
			return
		end
		for k, n in x.take or {} do
			b.take(k, n)
		end
		for k, n in x.give or {} do
			b.give(k, n)
		end
		if x.earn then
			b.earn(x.earn, "quest")
		end
		if x.drop then
			b.relics[x.drop] = nil
		end
		if x.rumor then
			b.rumor(x.rumor)
		end
		if x.know then
			e.facts["know:" .. x.know] = true
		end
		if x.offer then
			quests.offer(e, x.offer)
		end
		if x.accept then
			quests.accept(e, x.accept)
		end
		if x.decline then
			quests.decline(e, x.decline)
		end
		if x.fact then
			for _, f in list(x.fact) do
				e.facts[f] = true
			end
			quests.settle(e)
		end
		b.flush()
		if x.call then
			b.calls[x.call](id)
		end
	end

	-- Dialogue.
	local function send(out: { any }, body: any)
		table.insert(out, { type = "Sheet", kind = "dialogue", body = body })
	end
	local LEVELS = { "Seen", "Met", "Familiar", "Trusted" }
	local function level(id: string): number
		local k = b.know[id]
		local n = if k then k.p or 0 else 0
		return if n >= 6 then 4 elseif n >= 2 then 3 elseif k then 2 else 1
	end
	-- Shows any set of options. Each option is { label, run = fn -> next node or nil }.
	function b.show(out: { any }, id: string, name: string, text: string, options: { any })
		local labels = {}
		while #options > 8 do
			table.remove(options, #options - 1)
		end
		for i, o in options do
			labels[i] = o.label
		end
		b.conv = { id = id, name = name, options = options }
		local person = people.byId[id] ~= nil
		send(out, {
			id = id,
			name = name,
			text = text,
			options = labels,
			level = if person then LEVELS[level(id)] else nil,
			plain = not person or nil,
		})
	end
	function b.close(out: { any })
		b.conv = nil
		send(out, { closed = true })
	end
	function b.kCha(): number
		return stats.kOf(a.byId[boss().id].stats, "CHA")
	end

	local function recruitOptions(id: string, into: { any })
		local def = people.byId[id]
		local r = def.recruit
		local function opt(label: string, run: any)
			table.insert(into, { label = label, run = run })
		end
		local function reply(out: { any }, text: string)
			b.show(out, id, def.name, text, { { label = "Goodbye." } })
		end
		local function join(out: { any }, o: any?)
			local ok, why = b.join(id, o)
			if ok then
				b.close(out)
			else
				reply(out, why)
			end
		end
		if p.byId[id] then
			if not b.crew[id].temp then
				opt("Let's part ways.", function(out)
					b.leave(id)
					b.close(out)
				end)
			end
			return
		end
		for _, route in core.routes(def, { facts = e.facts, day = day() }) do
			if route == "invite" then
				opt("Will you travel with me?", function(out)
					join(out)
				end)
			elseif route == "expedition" then
				opt("Will you come along for a day?", function(out)
					join(out, { ends = st.clock.elapsed + DAY })
				end)
			elseif route == "hire" then
				opt(string.format("Hire for %d tallies.", r.cost), function(out)
					if #p.members >= 3 then
						reply(out, "Your party is full.")
					elseif b.pay(r.cost, "hire") then
						join(out)
					else
						reply(out, "Come back when you have the tallies.")
					end
				end)
			elseif route == "debt" then
				opt(string.format("I'll cover your %d-tally debt.", r.debt), function(out)
					if b.pay(r.debt, "debt") then
						b.fact("debt:" .. id)
						reply(out, "You'd do that? Then count me in whenever you ask.")
					else
						reply(out, "Kind of you, but you haven't got it.")
					end
				end)
			elseif route == "persuade" and (b.know[id].no or -1) < day() then
				opt("Would you travel with me?", function(out)
					local pr = core.prompts[r.concern]
					local function answer(right: boolean)
						return function(o2: { any })
							if
								core.persuade(
									right,
									e.facts["know:" .. r.concern] == true or level(id) >= 3,
									b.kCha()
								)
							then
								join(o2)
							else
								b.know[id].no = day()
								reply(o2, "I don't think so. Ask me another day.")
							end
						end
					end
					b.show(out, id, def.name, pr.text, {
						{ label = pr.wrong, run = answer(false) },
						{ label = pr.right, run = answer(true) },
					})
				end)
			end
		end
	end

	function b.open(out: { any }, id: string, name: string?, key: string?)
		local tree = bind.talk[id]
		if not key then
			key = "start"
			for _, en in tree.entry or {} do
				if b.check(en.when) then
					key = en.node
					break
				end
			end
		end
		local node = tree[key]
		local title = name or people.byId[id].name
		local options = {}
		local last = nil
		for i, o in node.options do
			if b.check(o.when) then
				local entry = {
					label = o.label,
					run = function(o2: { any })
						if not b.check(o.when) then
							return
						end
						local k = b.know[id]
						if o.gain and k and k.d ~= day() then
							k.d, k.p = day(), (k.p or 0) + 1
						end
						b.conv = nil
						b.pending = o2
						b.apply(o.act, id)
						b.pending = nil
						b.sync()
						if o.next then
							b.open(o2, id, title, o.next)
						elseif not b.conv then
							table.insert(
								o2,
								1,
								{ type = "Sheet", kind = "dialogue", body = { closed = true } }
							)
						end
					end,
				}
				if i == #node.options and not o.act and not o.next then
					last = entry
				else
					table.insert(options, entry)
				end
			end
		end
		if key == "start" then
			for _, fn in b.extra do
				for _, o in fn(id) do
					table.insert(options, o)
				end
			end
			if people.byId[id] then
				recruitOptions(id, options)
			end
		end
		if last then
			table.insert(options, last)
		end
		b.show(out, id, title, node.text, options)
	end

	local function meet(id: string)
		b.know[id] = b.know[id] or {}
		e.facts["met:" .. id] = true
		if v.spots[id].key == "16_6" then
			e.facts.met_resident = true
			if not (b.crew[GARETH] and b.crew[GARETH].temp) then
				e.facts.settled = true
			end
		end
		quests.settle(e)
		b.flush()
		b.sync()
	end
	b.meet = meet

	local function inReach(id: string): boolean
		local l = lead()
		if p.byId[id] then
			return true
		end
		local rec = b.recs[id]
		if rec then
			return table.find(ui.order, rec) ~= nil
				and movement.distance(l.mover.x, l.mover.z, rec.x, rec.z) <= 4
		end
		local pt = v.points[id]
		return pt == nil or movement.distance(l.mover.x, l.mover.z, pt.x + 0.5, pt.z + 0.5) <= 4
	end

	local talk = st.commands.Talk
	st.commands.Talk = function(cmd: any, out: { any }): (boolean, string?)
		local f = a.byId[cmd.id]
		if f and f.spared then
			return talk(cmd, out)
		end
		local me = a.byId[lead().id]
		carry.release(a, me)
		if not inReach(cmd.id) then
			return false, "Move closer to talk"
		end
		if cmd.choice == 0 then
			if not b.recs[cmd.id] then
				return false, "No one there"
			elseif a.active then
				return false, "Not during combat"
			end
			meet(cmd.id)
			b.open(out, cmd.id)
		else
			local c = b.conv
			local o = c and c.id == cmd.id and c.options[cmd.choice]
			if not o then
				return false, "That conversation has ended"
			end
			b.conv = nil
			if o.run then
				o.run(out)
			end
			if not b.conv and not (out[1] and out[1].kind == "dialogue") then
				b.close(out)
			end
			b.drain(out)
		end
		b.drain(out)
		return true, nil
	end
	-- The HUD shows one notice at a time, so notices from the same moment are joined.
	function b.drain(out: { any })
		local lines = {}
		for _, ev in b.out do
			if ev.type == "Notice" then
				table.insert(lines, ev.text)
			else
				table.insert(out, ev)
			end
		end
		if #lines > 0 then
			table.insert(out, { type = "Notice", text = table.concat(lines, "\n"), long = true })
		end
		table.clear(b.out)
	end

	-- Scripted calls.
	b.calls.rescue = function()
		local ok, why = b.join(GARETH, { temp = true })
		if ok then
			b.fact("rescued")
			if b.onRescue then
				b.onRescue()
			end
		else
			say(why)
		end
	end
	b.calls.part = function()
		b.leave(GARETH, "gareth_wait")
		e.facts.gave_gareth = true
		b.fact("settled")
	end
	b.calls.trade = function()
		local ok, why = st.commands.RequestSheet({ kind = "trade" }, b.pending)
		if not ok then
			say(why)
		end
	end
	b.calls.practice = function()
		b.fact("practiced")
		say("Alis: Strike, then dodge out of the marked area. Hold block against heavy blows.")
	end
	b.calls.fight_toren = function()
		local rec = b.recs[TOREN]
		b.move(TOREN, "gone")
		local me = a.byId[lead().id]
		for i, id in { "toren_f", "scav_f" } do
			local f = a.byId[id]
				or encounter.foe(id, "tpl.npc.barkcutter", rec.x - (i - 1) * 2, rec.z, { group = "shed" })
			if not a.byId[id] then
				encounter.add(a, f)
			end
			f.keep = true
			a.onAttacked(f, me)
		end
		b.dress()
		b.marks.shed = true
	end
	function b.dress()
		local f = a.byId.toren_f
		if f then
			f.name, f.essential = "Toren Kestil", true
		end
	end
	b.dress()

	-- World points.
	function b.live(pt: any): boolean
		if pt.kind == "loot" or pt.kind == "relic" or pt.kind == "tree" then
			return not e.facts["use:" .. pt.id]
		elseif pt.kind == "parley" then
			return b.parley ~= nil and b.parley()
		end
		return true
	end
	function b.nearest(x: number, z: number): (any, number)
		local best, bd = nil, 2.6
		for _, pt in v.pointList do
			local d = movement.distance(x, z, pt.x + 0.5, pt.z + 0.5)
			if d <= bd and b.live(pt) then
				best, bd = pt, d
			end
		end
		for _, pt in b.temp or {} do
			local d = movement.distance(x, z, pt.x + 0.5, pt.z + 0.5)
			if d <= bd then
				best, bd = pt, d
			end
		end
		return best, bd
	end

	local function camp(out: { any })
		local who = lead().id
		local function act(kind: string, fallback: () -> string?)
			return function()
				local res = contracts.call(st, "survival", kind, nil, who)
				if res == nil then
					local why = fallback()
					if why then
						say(why)
						return
					end
				elseif res ~= true then
					say(tostring(res))
					return
				end
				b.fact("camp:" .. kind)
				if kind == "rest" then
					b.marks.shelter = true
					a.shelterX, a.shelterZ = v.spot("shelter")
					table.insert(b.out, { type = "Checkpoint" })
				end
			end
		end
		-- Stand-ins until the M2 survival provider is connected.
		b.show(out, "pt.first_camp", "Campfire", "A sheltered fire. Nothing hunts here.", {
			{
				label = "Eat",
				run = act("eat", function()
					if b.count("item.berries") > 0 then
						b.take("item.berries", 1)
					elseif b.count("item.raw_fish") > 0 then
						b.take("item.raw_fish", 1)
					else
						return "You have nothing to eat"
					end
					say("You eat by the fire")
					return nil
				end),
			},
			{
				label = "Treat wounds or make a bandage",
				run = act("treat", function()
					local hurt = false
					for _, m in p.members do
						local f = a.byId[m.id]
						hurt = hurt or f.hp < f.maxHp or f.wounded
					end
					if hurt and b.count("item.bandage") > 0 then
						b.take("item.bandage", 1)
						for _, m in p.members do
							local f = a.byId[m.id]
							f.hp, f.wounded = f.maxHp, false
						end
						say("You bind your wounds")
					elseif b.count("item.fiber") >= 2 then
						b.take("item.fiber", 2)
						b.give("item.bandage", 1)
						say("You make a bandage")
					elseif b.count("item.bandage") > 0 then
						say("No one is hurt. You check your bandages")
					else
						return "You need a bandage or 2 fiber"
					end
					return nil
				end),
			},
			{
				label = "Rest",
				run = act("rest", function()
					for _, m in p.members do
						local f = a.byId[m.id]
						f.hp, f.fatigue = f.maxHp, 0
					end
					say("You rest. This camp is now your shelter")
					return nil
				end),
			},
			{ label = "Leave", run = nil },
		})
	end

	function b.use(pt: any, out: { any })
		local k = pt.kind
		if k == "loot" then
			for _, s in pt.items do
				b.give(s[1], s[2])
				say(string.format("Took %d %s", s[2], (inventory.def(s[1]) :: any).name))
			end
		elseif k == "relic" then
			b.relic(pt.relic)
		elseif k == "tree" then
			ow.cleared[pt.id] = true
			local cx, cz = world.parseKey(pt.key)
			v.setBlock(world.cell(ow.world, cx, cz), pt, false)
			say("You drag the fallen tree off the road")
		elseif k == "camp" then
			camp(out)
			return
		elseif k == "notices" then
			b.open(out, pt.id, "Notices")
			return
		elseif k == "parley" then
			b.openParley(out)
			return
		elseif k == "temp" then
			pt.run(out)
			return
		elseif k == "later" then
			say(pt.label .. ": this site opens in a later version")
			return
		else
			say(pt.text)
		end
		if k == "loot" or k == "relic" or k == "tree" then
			table.insert(ow.changed, { key = pt.key, id = pt.id, gone = true })
		end
		b.fact("use:" .. pt.id)
	end

	ui.talk = function(rec: any, out: { any })
		return st.commands.Talk({ id = rec.def.id, choice = 0 }, out)
	end

	local interact = st.commands.Interact
	st.commands.Interact = function(cmd: any, out: { any }): (boolean, string?)
		local l = lead()
		local f = a.byId[l.id]
		if
			st.clock.speed ~= 0
			and f.state == "up"
			and not a.active
			and not (a.stealth and a.stealth.context(f))
		then
			local pt, d = b.nearest(l.mover.x, l.mover.z)
			local free = pt ~= nil
			for _, rec in ui.order do
				if movement.distance(l.mover.x, l.mover.z, rec.x, rec.z) < d then
					free = false
				end
			end
			for _, pos in a.packs do
				if movement.distance(l.mover.x, l.mover.z, pos.x, pos.z) <= 2.5 then
					free = false
				end
			end
			if free then
				b.use(pt, out)
				b.drain(out)
				return true, nil
			end
		end
		local ok, why = interact(cmd, out)
		b.drain(out)
		return ok, why
	end

	ow.onLookout = function(id: string)
		b.fact("look:" .. id)
	end
	local function gathered(def: string, n: number, key: string)
		if key == "14_3" and def == "item.wood" then
			b.marks.grove = (b.marks.grove or 0) + n
			if b.marks.grove >= 4 then
				b.fact("grove_wood")
			end
		end
	end
	ow.onGather = function(who: string, def: string, n: number, key: string)
		contracts.emit(st, { kind = "world.gathered", who = who, target = def, amount = n, group = key })
	end
	contracts.listen(st, function(ev: any)
		if ev.kind == "world.gathered" then
			gathered(ev.target, ev.amount or 1, ev.group)
		elseif ev.kind == "survival.ate" then
			b.fact("camp:eat")
		elseif ev.kind == "survival.treated" or (ev.kind == "craft.made" and ev.target == "item.bandage") then
			b.fact("camp:treat")
		elseif ev.kind == "survival.rested" then
			b.fact("camp:rest")
		end
	end)

	-- Journal and map.
	local journal = ui.providers.journal
	ui.providers.journal = function()
		local body = journal()
		local rows = {}
		local RANK =
			{ Active = 1, Offered = 2, Lead = 3, Declined = 4, Abandoned = 4, Failed = 5, Completed = 6 }
		for i, d in e.defs do
			local s = e.s[d.id]
			if s then
				local cur = quests.current(e, d.id)
				local steps = {}
				for _, stp in d.steps do
					table.insert(steps, { text = stp.text, done = quests.stepDone(e, stp) })
				end
				table.insert(rows, {
					id = d.id,
					name = d.name,
					state = s,
					tracked = e.track == d.id or nil,
					pinned = table.find(e.pins, d.id) ~= nil or nil,
					goal = if s == "Completed" then "Done." elseif cur then cur.text else "",
					steps = steps,
					canDrop = s == "Active" and not d.auto or nil,
					tags = d.tags,
					n = (if e.track == d.id then 0 else RANK[s]) * 100 + i,
				})
			end
		end
		table.sort(rows, function(x, y)
			return x.n < y.n
		end)
		body.quests, body.sample, body.live = rows, false, true
		local held = {}
		for id in b.relics do
			table.insert(held, data.relics[id])
		end
		table.sort(held)
		body.relics = held
		body.crew = {}
		for i = 2, #p.members do
			table.insert(body.crew, { id = p.members[i].id, name = p.members[i].name })
		end
		return body
	end
	st.commands.Quest = function(cmd: any, out: { any }): (boolean, string?)
		local ok, why = false, nil
		if cmd.op == "track" then
			ok = quests.follow(e, cmd.id)
		elseif cmd.op == "pin" then
			ok, why = quests.pin(e, cmd.id)
		elseif cmd.op == "drop" then
			ok = quests.abandon(e, cmd.id)
			quests.drain(e)
		end
		if not ok then
			return false, why or "Can't do that now"
		end
		table.insert(out, { type = "Sheet", kind = "journal", body = ui.providers.journal() })
		return true, nil
	end
	local map = ui.providers.map
	ui.providers.map = function()
		local body = map()
		for _, c in body.cells do
			local l = region.byCell[world.key(c.cx, c.cz)]
			if l and not (l.kind == "cache" and c.state == discovery.SEEN) then
				c.name = l.name
			end
		end
		return body
	end
	local inspect = ui.providers.inspect
	ui.providers.inspect = function(id: string?)
		local body = inspect(id)
		if body and id == "toren_f" then
			body.job = "Drifter"
		end
		return body
	end

	-- Where a step happens.
	function b.where(at: string?): (number?, number?)
		if not at then
			return nil, nil
		end
		local pt = v.points[at]
		if pt then
			return pt.x + 0.5, pt.z + 0.5
		end
		local rec = b.recs[at]
		if rec then
			return rec.x, rec.z
		end
		local look = string.match(at, "^look:(.+)$")
		local l = region.byId[look or at]
		if l then
			local t = v.templates[world.key(l.cx, l.cz)]
			if look and t and t.lookout then
				return l.cx * 32 + t.lookout.x + 0.5, l.cz * 32 + t.lookout.z + 0.5
			end
			return l.cx * 32 + 16, l.cz * 32 + 16
		end
		return nil, nil
	end

	if b.marks.shelter then
		a.shelterX, a.shelterZ = v.spot("shelter")
	end
	b.sync()
	quests.settle(e)
	b.flush()

	local function place(id: string, def: string, spot: string)
		if a.byId[id] or e.facts["gone:" .. id] then
			return
		end
		local x, z = v.spot(spot)
		local f = encounter.foe(id, def, x, z)
		f.keep = true
		encounter.add(a, f)
	end
	place("hound_v", "creature.greyroot_hound_weak", "hound")
	if a.byId.hound_v then
		a.byId.hound_v.homeFx, a.byId.hound_v.homeFz = 0, 1
	end
	for i = 1, 3 do
		place("sheep" .. i, "creature.hearth_sheep", "sheep" .. i)
	end

	local ticks = 0
	st.extra.onGive = function(_from: string, to: string)
		if to == GARETH then
			b.fact("gave_gareth")
		end
	end

	table.insert(st.hooks, function(_dt: number, out: { any })
		ticks += 1
		if a.active and not e.facts.fought then
			e.facts.fought = true
		end
		if ticks % 5 == 0 then
			local l = lead()
			local loc = v.locationAt(l.mover.x, l.mover.z)
			if loc and not e.facts["visit:" .. loc.id] then
				contracts.emit(st, { kind = "world.visited", who = l.id, target = loc.id })
				if
					loc.id == "loc.vw.overlook"
					or loc.id == "site.vw.fenrahollow"
					or loc.id == "loc.vw.asterisk"
				then
					e.facts.near_village = true
				end
				b.fact("visit:" .. loc.id)
			end
			if l.mover.x > 12 * 32 + 4 and not e.facts.east_of_tree then
				b.fact("east_of_tree")
			end
			if b.marks.events and not e.facts.arc_idle and st.clock.elapsed - b.marks.events >= 7 * DAY then
				b.fact("arc_idle")
			end
			b.marks.cash = ui.cash
			local h = a.byId.hound_v
			if h and h.state ~= "up" and not a.active then
				e.facts["gone:hound_v"] = true
				encounter.remove(a, "hound_v")
			end
			if b.marks.shed and not a.active then
				local won = true
				for _, id in { "toren_f", "scav_f" } do
					local f = a.byId[id]
					won = won and (f == nil or f.state ~= "up")
				end
				if won then
					encounter.remove(a, "toren_f")
					encounter.remove(a, "scav_f")
					b.marks.shed = nil
					b.move(TOREN, nil)
					b.fact("relics_back")
				end
			end
			if not a.active then
				for id, c in b.crew do
					if c.ends and st.clock.elapsed >= c.ends then
						b.leave(id)
					end
				end
				for def, n in b.owed do
					if inventory.add(b.purse(), { def = def, qty = n }) then
						b.owed[def] = nil
						dirty()
					end
				end
			end
		end
		for _, ev in out do
			if ev.type == "CombatEnd" and ev.wipe and b.marks.shed then
				encounter.remove(a, "toren_f")
				encounter.remove(a, "scav_f")
				b.marks.shed = nil
				b.move(TOREN, nil)
			end
		end
		b.drain(out)
	end)

	local view = st.snapshotParts.stealth
	st.snapshotParts.stealth = function()
		local s = view()
		if not s.act and not a.active then
			local l = lead()
			local pt, d = b.nearest(l.mover.x, l.mover.z)
			if pt then
				local free = true
				for _, rec in ui.order do
					free = free and movement.distance(l.mover.x, l.mover.z, rec.x, rec.z) >= d
				end
				if free then
					s.prompt = pt.label
				end
			end
		end
		return s
	end
	local wv = st.snapshotParts.world
	st.snapshotParts.world = function()
		local s = wv()
		local loc = region.byCell[s.cell]
		if loc then
			s.biome = loc.name
		end
		return s
	end
	st.snapshotParts.story = function()
		local s: any = {}
		local id = e.track
		local cur = id and quests.current(e, id)
		if cur then
			s.goal = cur.text
			local x, z = b.where(cur.at)
			if x and z then
				local l = lead()
				local dx, dz = x - l.mover.x, z - l.mover.z
				s.dist = math.floor(math.sqrt(dx * dx + dz * dz))
				local DIRS = { "E", "SE", "S", "SW", "W", "NW", "N", "NE" }
				s.dir = DIRS[math.floor(math.atan2(dz, dx) / (math.pi / 4) + 0.5) % 8 + 1]
			end
		end
		return s
	end
	return b
end

return bind
