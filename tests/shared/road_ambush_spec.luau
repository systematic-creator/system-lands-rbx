--!strict
local t = require("./harness")
local s = require("./story")
local road = require("../../shared/sim/stealth/road_ambush")
local rescue = require("../../shared/api/rescue")
local stats = require("../../shared/system/stats")
local creatures = require("../../shared/data/creatures")
local contracts = require("../../shared/api/contracts")
local actions = require("../../shared/sim/combat/actions")
local knockout = require("../../shared/sim/stealth/knockout")
local movement = require("../../shared/sim/movement")
local v = require("../../shared/sim/valewood")

local G = "npc.gareth_ashwood"
local function heard(out: { any }, text: string): boolean
	for _, e in out do
		if e.type == "Notice" and string.find(e.text, text, 1, true) then
			return true
		end
	end
	return false
end
local function kinds(st: any): { [string]: any }
	local got = {}
	contracts.listen(st, function(e)
		got[e.kind] = e
	end)
	return got
end
local function scene(obs: number): (any, any, any, any, number, number)
	local st, b = s.new()
	assert(b.join(G))
	local ok, why = s.cmd(st, { type = "TestFight", kind = "road" .. obs })
	assert(ok, why)
	local cx, cz = road.centre("15_6")
	return st, b, st.extra.combat, st.extra.rescue, cx, cz
end

t.test("checks read PERCEPTION, not WIS", function()
	local wise = stats.effective(stats.base(), { WIS = 5 })
	local keen = stats.effective(stats.base(), { PERCEPTION = 5 })
	t.eq(road.score(wise, 1), 0)
	t.eq(road.score(keen, 1), 5)
	t.eq(road.score(stats.base(), 6), 5)
	for id, def in creatures.foes do
		t.ok(type(def.per) == "number", id)
	end
end)
t.test("each check runs once", function()
	local ev = {}
	t.eq(road.check(ev, 13, { { id = "a", score = 20 } }), nil)
	local i, by = road.check(ev, 12, { { id = "a", score = 9 } })
	t.eq(i, 1)
	t.eq(by, nil)
	t.eq(road.check(ev, 11, { { id = "a", score = 20 } }), nil)
	i, by = road.check(ev, 8, { { id = "a", score = 9, sees = false }, { id = "b", score = 5 } })
	t.eq(i, 2)
	t.eq(by, "b")
end)
t.test("the last-moment check needs 2", function()
	local i, by = road.check({}, 4, { { id = "a", score = road.score(stats.base(), 1) } })
	t.eq(i, 3)
	t.eq(by, nil)
	i, by = road.check({}, 4, { { id = "a", score = 1 } })
	t.eq(by, nil)
	local keen = stats.effective(stats.base(), { PERCEPTION = 2 })
	i, by = road.check({}, 4, { { id = "a", score = road.score(keen, 1) } })
	t.eq(by, "a")
end)
t.test("group sizes and limits", function()
	t.eq(road.size("Calm", 4, 3), 1)
	t.eq(road.size("Standard", 4, 3), 2)
	t.eq(road.size("Standard", 1, 3), 1)
	t.eq(road.size("Eventful", 4, 1), 2)
	t.eq(road.size("Eventful", 4, 3), 4)
	t.eq(road.size("Standard", 0, 3), 0)
	local function c(over: any?): string?
		local x: any = { site = "9_6", now = 5000, events = true, people = 2, dist = 25 }
		for k, val in over or {} do
			x[k] = val
		end
		return road.blocked(x)
	end
	t.eq(c(), nil)
	for _, o in
		{
			{ events = false },
			{ active = true },
			{ threat = true },
			{ ready = 5001 },
			{ loaded = 4900 },
			{ lastMajor = 4500 },
			{ last = 4000 },
			{ wounded = 2 },
			{ busy = true },
			{ site = "16_8" },
			{ dist = 19 },
			{ finale = true },
			{ site = "16_6" },
		} :: { any }
	do
		t.ok(c(o) ~= nil)
	end
	t.eq(c({ site = "16_8", cleared = true }), nil)
end)
t.test("every site has reachable signs and posts", function()
	local st = s.new()
	for key in road.SITES do
		local x, z = road.centre(key)
		t.ok(movement.walkable(st.party.terrain, x, z), key)
		for _, g in road.signs(key) do
			t.ok(movement.walkable(st.party.terrain, g.x + 0.5, g.z + 0.5), key .. g.id)
		end
		for i = 1, 2 do
			t.ok(movement.walkable(st.party.terrain, v.spot(key .. "/ambush" .. i)), key)
		end
	end
end)

t.test("caught by the ambush", function()
	local st, b, a, api, cx, cz = scene(1)
	local ev = api.event()
	-- Exactly the difficulty 2 of the last-moment check.
	a.byId[G].stats.PERCEPTION = stats.base().PERCEPTION + 2
	t.eq(#ev.ids, 2)
	t.eq(#b.temp, 4)
	local g = b.temp[1]
	s.at(st, g.x + 0.5, g.z + 0.5)
	local _, _, out = s.cmd(st, { type = "Interact" })
	t.ok(heard(out, "Cart goods"))
	s.at(st, cx - 7, cz)
	t.eq(ev.phase, "hidden")
	for _, f in st.snapshotParts.combat().foes do
		t.ok(not table.find(ev.ids, f.id), "hidden")
	end
	for _, m in st.party.members do
		m.mover.x = cx - 3.5
	end
	out = s.play(st, 0.2)
	t.ok(heard(out, "Ambush!"))
	t.eq(ev.phase, "warn")
	t.ok(a.byId[G].braced)
	s.play(st, 2)
	t.ok(not a.active, "braced warning lasts 2.5 s")
	s.play(st, 1)
	t.ok(a.active)
	for _, id in ev.ids do
		actions.hurt(a, a.byId[id], 500)
	end
	s.play(st, 0.5)
	t.eq(api.event(), nil)
	t.eq(api.last, "won")
	t.eq(#b.temp, 0)
end)
t.test("an unbraced target takes the opener", function()
	local st, _, a, api, cx, cz = scene(1)
	a.byId.m1.stats.PERCEPTION, a.byId[G].stats.PERCEPTION = stats.base().PERCEPTION, stats.base().PERCEPTION
	s.at(st, cx - 3.5, cz)
	local ev = api.event()
	t.eq(ev.braced, nil)
	s.play(st, 1.5)
	t.eq(ev.phase, "fight")
	for _ = 1, 80 do
		s.play(st, 0.1)
		if a.byId.m1.ambushed or a.byId[G].ambushed then
			break
		end
	end
	t.ok(a.byId.m1.ambushed or a.byId[G].ambushed)
end)
t.test("spotted early with Gareth, then pay", function()
	local st, _, a, api, cx, cz = scene(6)
	local got = kinds(st)
	s.at(st, cx - 7.5, cz)
	local ev = api.event()
	t.eq(ev.phase, "spotted")
	t.eq(got["observe.ambush"].who, G)
	t.ok(not a.byId[ev.ids[1]].hidden)
	local st2, b2 = s.reload(st)
	t.eq(st2.extra.rescue.event().phase, "spotted")
	t.eq(#b2.temp, 4)
	s.at(st2, cx - 2.5, cz)
	t.eq(b2.conv.id, "road_ambush")
	local before = b2.purse().tallies
	t.ok(s.cmd(st2, { type = "Talk", id = "road_ambush", choice = 1 }))
	t.eq(b2.purse().tallies, before - 5)
	t.eq(st2.extra.rescue.last, "paid")
	local st3 = s.reload(st2)
	t.ok(st3.extra.rescue.ready > st3.clock.elapsed + 1100, "cooldown survives")
end)
t.test("warn the caravan driver", function()
	local st, b, _, api, cx, cz = scene(6)
	s.at(st, cx - 7.5, cz)
	s.pick(st, s.talk(st, "npc.esi_merret"), "Warn her")
	t.eq(b.standing["faction.hearth_council"].standing, 2)
	t.eq(api.last, "warned")
end)
t.test("leaving unseen earns practice", function()
	local st, _, _, api, cx, cz = scene(1)
	local got = kinds(st)
	s.at(st, cx - 14, cz)
	s.at(st, cx - 40, cz)
	t.eq(api.last, "left")
	t.ok(got["stealth.avoided"])
end)
t.test("calm warning", function()
	local st, b = s.new()
	local api = st.extra.rescue
	t.ok(not api.start("9_6"))
	t.ok(api.start("9_6", { test = true, setting = "Calm" }))
	t.eq(#api.event().ids, 1)
	t.eq(#b.temp, 0)
	local cx, cz = road.centre("9_6")
	s.at(st, cx - 2, cz)
	t.ok(s.cmd(st, { type = "Talk", id = "road_ambush", choice = 2 }))
	t.eq(api.last, "talked")
	t.ok(not s.cmd(st, { type = "TestFight", kind = "road1" }), "needs Gareth")
end)

t.test("the captor patrols with a 10 s gap", function()
	local gap = 0
	for i = 0, 299 do
		local _, _, _, _, g = rescue.patrolAt(i / 10)
		gap += if g then 1 else 0
	end
	t.eq(gap, 100)
	local st = s.new()
	local f = st.extra.combat.byId.captor_f
	s.at(st, 4 * 32 + 15.5, 6 * 32 + 20)
	t.ok(st.snapshotParts.story().tip)
	st.clock.elapsed = 44
	s.play(st, 6)
	t.near(f.mover.x, 4 * 32 + 12.5, 0.3)
end)
t.test("sneak in during the gap and free Gareth", function()
	local st, b = s.new()
	local got = kinds(st)
	local a = st.extra.combat
	s.cmd(st, { type = "SetSneak", member = "m1", on = true })
	st.clock.elapsed = 43.5
	s.at(st, 4 * 32 + 16, 6 * 32 + 11.5)
	local gx, gz = v.spot(G)
	local m = st.party.members[1].mover
	for _ = 1, 100 do
		local d = movement.distance(m.x, m.z, gx, gz)
		if d < 1.5 then
			break
		end
		s.cmd(st, { type = "Steer", dx = (gx - m.x) / d, dz = (gz - m.z) / d })
		s.play(st, 0.1)
	end
	s.cmd(st, { type = "Steer", dx = 0, dz = 0 })
	t.ok(not a.active)
	t.eq(a.byId.captor_f.meter.state, "Unaware")
	s.pick(st, s.talk(st, G), "Untie")
	t.ok(b.has("rescued"))
	t.ok(got["stealth.passed"])
end)
t.test("pay, fight or knock out the captor", function()
	local st, b = s.new()
	s.pick(st, s.sheet(s.use(st, "pt.parley")), "Pay")
	t.eq(b.purse().tallies, 5)
	local st2 = s.reload(st)
	t.eq(st2.extra.combat.byId.captor_f, nil)

	local st3 = s.new()
	s.pick(st3, s.sheet(s.use(st3, "pt.parley")), "Fight")
	s.play(st3, 0.3)
	local a = st3.extra.combat
	t.ok(a.active)
	actions.hurt(a, a.byId.captor_f, 500)
	s.play(st3, 1)
	t.eq(a.byId.captor_f, nil)

	local st4 = s.new()
	st4.clock.elapsed = 30
	local c = st4.extra.combat.byId.captor_f
	s.cmd(st4, { type = "SetSneak", member = "m1", on = true })
	s.at(st4, c.mover.x - 1, c.mover.z)
	t.eq(knockout.check(st4.extra.combat, st4.extra.combat.byId.m1, c), nil)
	t.ok(s.cmd(st4, { type = "Interact" }))
	s.play(st4, 1.5)
	t.eq(c.state, "ko")
	t.eq(s.reload(st4).extra.combat.byId.captor_f.state, "ko")
end)
t.finish("road_ambush_spec")
