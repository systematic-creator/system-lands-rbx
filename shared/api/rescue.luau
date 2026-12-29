--!strict
-- The captor's patrol and parley, the stealth lesson and live road ambushes (B125, B137).

local tune = require("../core/tune")
local tuning = require("../data/tuning")
local R = require("../data/quests/rescue")
local stats = require("../system/stats")
local codec = require("../save/codec")
local v = require("../sim/valewood")
local movement = require("../sim/movement")
local orders = require("../sim/orders")
local actions = require("../sim/combat/actions")
local encounter = require("../sim/combat/encounter")
local targeting = require("../sim/ai/targeting")
local notice = require("../sim/stealth/notice")
local sight = require("../sim/stealth/sight")
local ambush = require("../sim/stealth/ambush")
local carry = require("../sim/stealth/carry")
local road = require("../sim/stealth/road_ambush")
local contracts = require("./contracts")
local combat = require("./combat")

local rescue: any = {}
local FOE = road.FOE
local GARETH, ESI = "npc.gareth_ashwood", "npc.esi_merret"

local tpl = v.templates["4_6"].patrol
local POST = {
	a = { 4 * 32 + tpl.a[1], 6 * 32 + tpl.a[2] },
	b = { 4 * 32 + tpl.b[1], 6 * 32 + tpl.b[2] },
}

-- Where the captor should be at time t: x, z, facing x, facing z, and whether this is the gap.
function rescue.patrolAt(t: number): (number, number, number, number, boolean)
	t %= tpl.period
	for _, leg in R.patrol do
		if t < leg.secs then
			if leg.at then
				local q = POST[leg.at]
				return q[1], q[2], leg.face[1], leg.face[2], leg.gap == true
			end
			local q, o, k = POST[leg.from], POST[leg.to], t / leg.secs
			return q[1] + (o[1] - q[1]) * k, q[2], if o[1] > q[1] then 1 else -1, 0, false
		end
		t -= leg.secs
	end
	return POST.b[1], POST.b[2], 1, 0, false
end

function rescue.install(st: any): any
	local p, w, a, b, ui = st.party, st.extra.world, st.extra.combat, st.extra.story, st.extra.sheets
	local s = a.stealth
	local api: any = { learned = {}, lesson = 1, shown = 0 }
	st.extra.rescue = api
	local function lead(): any
		return a.byId[b.lead().id]
	end
	local function drop(id: string)
		local f = a.byId[id]
		if f then
			if f.carriedBy and a.byId[f.carriedBy] then
				carry.release(a, a.byId[f.carriedBy])
			end
			encounter.remove(a, id)
		end
	end
	local function place(id: string, x: number, z: number, group: string): any
		local f = combat.addFoe(st, id, FOE, x, z, { group = group })
		f.keep = true
		return f
	end
	local function reply(out: { any }, id: string, name: string, text: string)
		b.show(out, id, name, text, { { label = "Leave." } })
	end

	-- The captor.
	local function captor(): any
		return a.byId[R.ID]
	end
	local function captorGone(text: string?)
		drop(R.ID)
		b.marks.captor = "gone"
		if text then
			b.say(text)
		end
	end
	if not captor() and not b.marks.captor and not b.has("rescued") then
		local x, z = rescue.patrolAt(st.clock.elapsed)
		place(R.ID, x, z, R.GROUP)
		combat.assignTiers(st)
	end
	if captor() then
		captor().name = "Barkcutter captor"
	end
	local function watching(f: any): boolean
		return f ~= nil and f.state == "up" and f.hostile == true and not notice.alert(f.meter)
	end
	b.parley = function()
		return watching(captor()) and not b.has("rescued")
	end
	b.openParley = function(out: { any })
		b.show(out, "pt.parley", "Barkcutter captor", R.parley, {
			{
				label = "Pay 5 tallies.",
				run = function(o: { any })
					if not b.parley() then
						return
					elseif b.pay(R.PRICE, "ransom") then
						captorGone("The captor takes the tallies and leaves")
					else
						reply(o, "pt.parley", "Barkcutter captor", '"Come back with five."')
					end
				end,
			},
			{
				label = "Fight.",
				run = function()
					if b.parley() then
						a.onAttacked(captor(), lead())
					end
				end,
			},
			{ label = "Back away." },
		})
	end
	b.onRescue = function()
		local f = captor()
		if watching(f) and not (s.groups[R.GROUP] and s.groups[R.GROUP].alerted) then
			s.pay("stealth.passed", lead(), f)
		end
	end
	s.onLetGo = function(f: any)
		if f.id == R.ID then
			b.marks.captor = "gone"
		end
	end

	-- Stealth lesson. Guidance (B074) may replace api.guiding.
	api.guiding = function(): boolean
		return w.base.player.guidance ~= false
	end
	contracts.listen(st, function(e: any)
		local map = {
			["stealth.distracted"] = "distract",
			["stealth.knockout"] = "knockout",
			["stealth.opener"] = "ambush",
		}
		if map[e.kind] then
			api.learned[map[e.kind]] = true
		end
	end)
	local function lesson(dt: number)
		local f, l = captor(), lead()
		if l.mover.sneaking then
			api.learned.sneak = true
			if a.field.cover(math.floor(l.mover.x), math.floor(l.mover.z)) then
				api.learned.cover = true
			end
		end
		if s.plan and s.plan.live then
			api.learned.ambush = true
		end
		api.tip = nil
		if not watching(f) or b.has("rescued") or not api.guiding() then
			return
		end
		if movement.distance(l.mover.x, l.mover.z, 4 * 32 + 18, 6 * 32 + 6.5) > R.NEAR then
			return
		end
		local cur = R.lessons[api.lesson]
		while cur and (api.learned[cur.id] or api.shown >= R.SHOW) do
			api.lesson += 1
			api.shown = 0
			cur = R.lessons[api.lesson]
		end
		if cur then
			api.shown += dt
			api.tip = cur
		end
	end

	-- Road ambushes. M4 calls api.start from the storyteller.
	local saved = w.base.storyteller or {}
	local ev = codec.copy((w.base.events or {}).road_ambush)
	api.ready = saved.road_ready or 0
	api.count = saved.road_count or 0
	api.sites = codec.copy(saved.road_sites or {})
	api.loaded = st.clock.elapsed
	b.temp = {}

	local function foes(): { any }
		local out = {}
		for _, id in if ev then ev.ids else {} do
			if a.byId[id] then
				table.insert(out, a.byId[id])
			end
		end
		return out
	end
	local function dress()
		b.temp = {}
		if not ev then
			return
		end
		for _, f in foes() do
			f.hidden = if ev.phase == "hidden" then true else nil
			f.lurk = ev.phase ~= "fight" and ev.phase ~= "warn"
		end
		if ev.braced then
			for _, id in ev.braced do
				if a.byId[id] then
					a.byId[id].braced = true
				end
			end
		end
		if not ev.calm then
			for _, g in road.signs(ev.site) do
				g.run = function()
					b.say(g.text)
				end
				table.insert(b.temp, g)
			end
		end
	end
	local function setting(): string
		return w.base.header.settings.rules["rule.storyteller"] or "Standard"
	end
	local function nearest(): (number, any)
		local best, who = math.huge, nil
		for _, m in p.members do
			local f = a.byId[m.id]
			local d = road.dist(ev.site, m.mover.x, m.mover.z)
			if f.state == "up" and d < best then
				best, who = d, f
			end
		end
		return best, who
	end
	api.event = function()
		return ev
	end
	-- Free generated outlaws. M4 replaces this with the real roster.
	api.free = function(): number
		return 4 - (if captor() then 1 else 0) - (if b.marks.shed then 1 else 0)
	end

	function api.finish(how: string, text: string?)
		if not ev then
			return
		end
		local first = foes()[1]
		local quiet = how == "left" or how == "won"
		if quiet and not ev.seen and not ev.calm and first then
			s.pay("stealth.avoided", lead(), first)
		end
		for _, id in ev.ids do
			drop(id)
		end
		for _, m in p.members do
			local f = a.byId[m.id]
			f.braced, f.ambushed = nil, nil
		end
		if b.conv and b.conv.id == "road_ambush" then
			b.close(b.out)
		end
		local rule = road.RULES[ev.setting] or road.RULES.Standard
		api.ready = math.floor(st.clock.elapsed) + rule.cooldown
		api.sites[ev.site] = math.floor(st.clock.elapsed)
		api.last = how
		ev = nil
		dress()
		if text then
			b.say(text)
		end
	end

	-- opts: { test = true, obs = n, setting = s, free = n, threat, busy, finale, lastMajor }
	function api.start(site: string, opts: any?): (boolean, string?)
		local o = opts or {}
		local def = road.SITES[site]
		if not def then
			return false, "No ambush site here"
		elseif ev then
			return false, "Another threat is active"
		end
		if not o.test then
			local dist, wounded = math.huge, 0
			for _, m in p.members do
				dist = math.min(dist, road.dist(site, m.mover.x, m.mover.z))
				wounded += if a.byId[m.id].wounded then 1 else 0
			end
			local why = road.blocked({
				site = site,
				now = st.clock.elapsed,
				events = b.marks.events ~= nil,
				threat = o.threat or a.active,
				finale = o.finale,
				ready = api.ready,
				loaded = api.loaded,
				lastMajor = o.lastMajor,
				last = api.sites[site],
				people = #p.members,
				wounded = wounded,
				busy = o.busy,
				cleared = def.after and b.has(def.after),
				dist = dist,
			})
			if why then
				return false, why
			end
		end
		local set = o.setting or setting()
		local rule = road.RULES[set] or road.RULES.Standard
		local n = road.size(set, o.free or api.free(), #p.members)
		if n == 0 then
			return false, "No outlaws are free"
		end
		api.count += 1
		local group = "road" .. api.count
		ev = {
			kind = road.EVENT,
			cause = if o.test then "test" else "storyteller",
			site = site,
			setting = set,
			calm = rule.calm,
			obs = o.obs,
			began = math.floor(st.clock.elapsed),
			phase = if rule.calm then "calm" else "hidden",
			done = 0,
			ids = {},
		}
		local cx, cz = road.centre(site)
		for i = 1, n do
			local x, z = v.spot(site .. "/ambush" .. ((i - 1) % 2 + 1))
			if i > 2 then
				x += def.axis[1] * 1.2
				z += def.axis[2] * 1.2
			end
			if rule.calm then
				x, z = cx, cz
			end
			local f = place(group .. "_" .. i, x, z, group)
			actions.face(f, cx, cz)
			f.homeFx, f.homeFz = f.mover.facingX, f.mover.facingZ
			table.insert(ev.ids, f.id)
		end
		combat.assignTiers(st)
		dress()
		return true, nil
	end

	local function fight()
		local _, t = nearest()
		ev.phase, ev.seen = "fight", true
		dress()
		for _, f in foes() do
			if f.state == "up" and t then
				f.spared, f.hostile = nil, true
				a.onAttacked(f, t)
				f.called = true
			end
		end
	end
	local function persuade(need: number): boolean
		local f = a.byId[p.members[1].id]
		return stats.check(f.stats, "CHA", contracts.prof(st, f.id, contracts.PROFS.persuasion), need)
	end
	local function offer()
		local options: { any } = {}
		local text
		if ev.calm then
			text = 'A Barkcutter blocks the road. "This stretch is ours today. Turn back."'
			table.insert(options, {
				label = "Turn back.",
				run = function()
					api.finish("left", "You leave the Barkcutter behind")
				end,
			})
			table.insert(options, {
				label = "Talk your way past (Easy).",
				run = function(o: { any })
					if persuade(0) then
						api.finish("talked", "The Barkcutter shrugs and lets you pass")
					else
						reply(o, "road_ambush", "Barkcutter", '"No. Turn around."')
					end
				end,
			})
		else
			text = 'Barkcutters step onto the road. "Five tallies to pass."'
			table.insert(options, {
				label = "Pay 5 tallies.",
				run = function()
					if b.pay(road.PRICE, "toll") then
						api.finish("paid", "The Barkcutters let you pass")
					else
						b.say("You don't have 5 tallies")
						fight()
					end
				end,
			})
			table.insert(options, {
				label = "Talk them down (Hard).",
				run = function()
					if persuade(10) then
						api.finish("talked", "The Barkcutters back off")
					else
						b.say("They aren't convinced")
						fight()
					end
				end,
			})
			table.insert(options, { label = "Fight.", run = fight })
		end
		b.show(b.out, "road_ambush", "Barkcutter", text, options)
	end

	table.insert(b.extra, function(id: string)
		if id == ESI and ev and ev.early and not ev.told then
			return {
				{
					label = "Warn her about the ambush on the road.",
					run = function()
						if ev and not ev.told then
							ev.told = true
							b.stand("faction.hearth_council", 2, road.EVENT)
							api.finish("warned", "Esi will keep the caravan off that road")
						end
					end,
				},
			}
		end
		return {}
	end)

	local function observe(): { any }
		local who = {}
		local murky = a.field.dark or api.fog == true
		for _, m in p.members do
			local f = a.byId[m.id]
			if f.state == "up" then
				local sees = not murky
				for _, g in b.temp do
					if sees then
						break
					end
					sees = sight.clear(a.field, m.mover.x, m.mover.z, g.x + 0.5, g.z + 0.5)
				end
				local lvl = ev.obs or contracts.prof(st, f.id, contracts.PROFS.observation)
				local row = { id = f.id, score = road.score(f.stats, lvl), sees = sees }
				-- In the test, Gareth calls it out.
				if ev.obs and f.id == GARETH then
					table.insert(who, 1, row)
				else
					table.insert(who, row)
				end
			end
		end
		return who
	end
	local function speaker(id: string, mine: string, theirs: string): string
		return if id == lead().id then mine else a.byId[id].name .. ": " .. theirs
	end

	local function watch(dt: number)
		local list = foes()
		local dist, t = nearest()
		local up, alert = 0, false
		for _, f in list do
			if f.state == "up" and f.hostile then
				up += 1
				alert = alert or notice.alert(f.meter)
			end
		end
		if up == 0 then
			if not a.active then
				api.finish("won", "The road is clear")
			end
			return
		end
		if alert and ev.phase ~= "fight" and ev.phase ~= "warn" then
			ev.phase = "fight"
			dress()
		end
		if ev.phase == "fight" then
			for _, f in list do
				if f.meter.state == "Alerted" then
					ev.seen = true
				end
			end
			if not alert and not a.active then
				api.finish("left", "You got away from the Barkcutters")
			end
			return
		end
		if not t then
			return
		end
		if ev.phase == "warn" then
			ev.left -= dt
			for _, f in list do
				actions.face(f, t.mover.x, t.mover.z)
			end
			if ev.left <= 1e-6 then
				ev.left = nil
				ev.phase = "fight"
				dress()
				for _, f in list do
					if f.state == "up" then
						a.onAttacked(f, t)
						f.called, f.spring = true, true
					end
				end
			end
			return
		end
		if dist <= 16 then
			ev.near = true
		end
		if (ev.near and dist > road.LEAVE and not ev.early) or st.clock.elapsed - ev.began >= 1200 then
			api.finish("left")
			return
		end
		if ev.phase == "hidden" then
			local i, by = road.check(ev, dist, observe())
			if i and i < 3 and by then
				ev.phase, ev.early = "spotted", true
				local f = a.byId[by]
				s.pay("observe.ambush", f, list[1])
				local line = speaker(by, "You spot Barkcutters hiding ahead", "Barkcutters hiding ahead!")
				if i == 1 then
					local ax = road.SITES[ev.site].axis
					local _, dir = road.bearing(ax[2], ax[1])
					line ..= ". A safe way around lies to the " .. dir
				end
				b.say(line)
				dress()
			elseif i == 3 then
				ev.phase, ev.seen = "warn", true
				ev.left = if by then road.WARN_BRACED else road.WARN
				if by then
					ev.braced = { by }
				end
				local f = list[1]
				local arrow, dir = road.bearing(f.mover.x - t.mover.x, f.mover.z - t.mover.z)
				b.say("[" .. arrow .. "] Ambush! Barkcutters burst out to the " .. dir)
				if by then
					b.say(speaker(by, "You glimpsed them in time and brace", "Look out!"))
				end
				dress()
			end
		elseif ev.phase == "spotted" or ev.phase == "calm" then
			local plan = s.plan
			if dist <= road.OFFER and not (plan and plan.live) then
				ev.phase, ev.seen = "offer", true
				dress()
				offer()
			end
		elseif ev.phase == "offer" then
			if not b.conv or b.conv.id ~= "road_ambush" then
				if ev.calm then
					api.finish("left", "The Barkcutter wanders off")
				else
					fight()
				end
			end
		end
	end

	-- Enemy behaviour.
	local drive = a.drive
	a.drive = function(arena: any, e: any, dt: number): boolean
		if drive(arena, e, dt) then
			return true
		end
		if e.id == R.ID and (e.meter.state == "Unaware" or e.meter.state == "Calm") then
			local x, z, fx, fz = rescue.patrolAt(st.clock.elapsed)
			e.homeX, e.homeZ = x, z
			local d = movement.distance(e.mover.x, e.mover.z, x, z)
			if d > 0.15 then
				targeting.moveTo(arena, e, x, z, dt)
			else
				e.mover.moving = false
				e.mover.facingX, e.mover.facingZ = fx, fz
			end
			return true
		elseif e.lurk and not notice.alert(e.meter) then
			e.mover.moving = false
			return true
		elseif e.spring then
			local t = e.focus and a.byId[e.focus]
			if not actions.canTarget(e, t) then
				e.spring = nil
			elseif targeting.inReach(arena, e, t) and actions.ready(e) then
				e.spring = nil
				movement.stop(e.mover)
				if actions.strike(arena, e, t, false, false) and not t.braced and not t.ambushed then
					ambush.mark(e, t)
				end
				return true
			end
		end
		return false
	end

	-- test.s7.road_ambush (spec 4.10).
	local tests = st.commands.TestFight
	st.commands.TestFight = function(cmd: any, out: { any }): (boolean, string?)
		local obs = if cmd.kind == "road1" then 1 elseif cmd.kind == "road6" then 6 else nil
		if not obs then
			return tests(cmd, out)
		elseif not tune.boolean(tuning, "test_build") then
			return false, "Not available"
		elseif a.active then
			return false, "Finish this fight first"
		elseif not p.byId[GARETH] then
			return false, "Rescue Gareth first"
		end
		api.finish("reset")
		ambush.cancel(a)
		local cx, cz = road.centre("15_6")
		for i, m in p.members do
			carry.release(a, a.byId[m.id])
			orders.clear(m.queue)
			movement.stop(m.mover)
			m.holding = false
			m.mover.x, m.mover.z = cx - 21, cz + (i - 1) * 0.8 - 0.4
			m.mover.facingX, m.mover.facingZ = 1, 0
		end
		local ok, why = api.start("15_6", { test = true, obs = obs, setting = "Standard", free = 2 })
		b.say("Walk east along the road (Observation " .. obs .. ")")
		b.drain(out)
		return ok, why
	end

	dress()
	table.insert(w.writers, function(out: any)
		out.events = out.events or {}
		out.events.road_ambush = if ev then codec.copy(ev) else nil
		if api.count > 0 then
			out.storyteller = out.storyteller or {}
			out.storyteller.road_ready, out.storyteller.road_count = api.ready, api.count
			out.storyteller.road_sites = codec.copy(api.sites)
		end
	end)

	local ticks = 0
	table.insert(st.hooks, function(dt: number, out: { any })
		ticks += 1
		lesson(dt)
		if ev then
			watch(dt)
		end
		if ticks % 5 == 0 and not a.active then
			local f = captor()
			if f and f.state == "surrendered" then
				captorGone("The captor gives up and flees")
			elseif f and b.has("rescued") and f.state == "up" then
				local d = actions.dist(f, lead())
				if d > 28 then
					captorGone()
				end
			elseif not f and not b.marks.captor and not b.has("rescued") then
				b.marks.captor = "gone"
			end
		end
		b.drain(out)
	end)

	local view = st.snapshotParts.stealth
	st.snapshotParts.stealth = function()
		local snap = view()
		if #b.temp > 0 then
			local l, signs = lead(), {}
			for _, g in b.temp do
				if movement.distance(l.mover.x, l.mover.z, g.x, g.z) <= 30 then
					table.insert(signs, { id = g.id, name = g.name, x = g.x + 0.5, z = g.z + 0.5 })
				end
			end
			snap.signs = signs
		end
		return snap
	end
	local story = st.snapshotParts.story
	st.snapshotParts.story = function()
		local snap = story()
		if api.tip then
			snap.tip, snap.touch, snap.pad = api.tip.text, api.tip.touch, api.tip.pad
		end
		return snap
	end
	local guide = ui.providers.guide
	ui.providers.guide = function()
		local body = guide()
		local entries = table.clone(body.entries)
		for _, l in R.lessons do
			table.insert(entries, { title = l.title, text = l.text })
		end
		return { entries = entries }
	end
	return api
end

return rescue
