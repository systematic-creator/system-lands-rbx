--!strict
local t = require("./harness")
local f = require("./fixture")
local s = require("./story")
local tags = require("../../shared/core/tags")
local quests = require("../../shared/system/quests")
local bind = require("../../shared/sim/quests_bind")
local people = require("../../shared/data/people")
local contracts = require("../../shared/api/contracts")
local play = require("../../shared/api/play")
local world = require("../../shared/sim/world")
local v = require("../../shared/sim/valewood")

local function Q(k: string): string
	return "quest.vw." .. k
end

t.test("engine states, early objectives, tracking and pins", function()
	local defs = {}
	for i = 1, 4 do
		defs[i] = { id = "q" .. i, steps = { { any = { "f" .. i } } } }
	end
	defs[4].auto, defs[4].needs = true, { "done:q1" }
	local e = quests.new(defs)
	quests.fact(e, "f1")
	t.ok(quests.offer(e, "q1"))
	t.ok(quests.decline(e, "q1"))
	t.ok(quests.accept(e, "q1"))
	t.eq(e.s.q1, "Completed")
	t.eq(e.s.q4, "Active")
	t.ok(not quests.abandon(e, "q4"))
	quests.accept(e, "q2")
	quests.accept(e, "q3")
	t.ok(quests.pin(e, "q2") and quests.pin(e, "q3"))
	t.ok(not quests.pin(e, "q4"))
	t.ok(quests.follow(e, "q2"))
	t.ok(quests.abandon(e, "q2"))
	t.eq(e.track, "q3")
	t.ok(quests.accept(e, "q2"))
	quests.fail(e, "q3")
	t.ok(not quests.canTake(e, "q3"))
end)

t.test("content is consistent", function()
	local st, b = s.new()
	for _, d in bind.defs do
		for _, id in d.tags do
			t.ok(tags.canonical(f.index, id), id)
		end
		for _, stp in d.steps do
			t.ok(stp.at == nil or b.where(stp.at) ~= nil, d.id)
		end
	end
	for _, p in people.list do
		t.ok(bind.talk[p.id], p.id)
		for _, id in p.tags do
			t.ok(tags.canonical(f.index, id), id)
		end
	end
	for id, tree in bind.talk do
		for key, node in tree do
			if key ~= "entry" then
				for _, o in node.options do
					t.ok(o.next == nil or tree[o.next], id .. " " .. key)
					local c = o.act and o.act.call
					t.ok(c == nil or b.calls[c], tostring(c))
				end
			end
		end
	end
	t.eq(play.snapshot(st).world.biome, "Awakening Clearing")
end)

t.test("the opening runs from the clearing to Asterisk", function()
	local st, b = s.new()
	t.eq(b.e.s[Q("wake")], "Active")
	s.use(st, "pt.bundle")
	t.eq(b.count("item.wood"), 2)
	s.use(st, "pt.tracks_west")
	t.eq(b.e.s[Q("rescue")], "Active")
	s.pick(st, s.talk(st, bind.GARETH), "Untie")
	t.eq(#st.party.members, 2)
	t.ok(b.leadership)
	t.ok(s.cmd(st, { type = "GiveItem", from = "m1", to = bind.GARETH, index = 1, qty = 1 }))
	t.eq(b.e.s[Q("rescue")], "Completed")
	s.at(st, 6 * 32 + 10.5, 5 * 32 + 11.5)
	t.ok(s.cmd(st, { type = "Interact" }))
	s.use(st, "pt.tracks_east")
	t.eq(b.e.s[Q("village")], "Completed")
	for _, o in { "Eat", "Treat", "Rest" } do
		s.pick(st, s.sheet(s.use(st, "pt.first_camp")), o)
	end
	t.eq(b.e.s[Q("camp")], "Completed")
	s.use(st, "pt.fallen_tree")
	s.at(st, 12 * 32 + 8, 208.5)
	t.eq(b.e.s[Q("tracks")], "Completed")
	s.talk(st, "npc.brenna_hollis")
	t.eq(b.e.s[Q("asterisk")], "Active")
	local before = b.count("item.berries")
	s.pick(st, s.talk(st, bind.GARETH), "part ways")
	t.eq(#st.party.members, 1)
	t.eq(b.count("item.berries"), before)
	t.eq(b.count("item.simple_bow"), 0)
	t.eq(b.e.s[Q("home_news")], "Active")

	local st2, b2 = s.reload(st)
	local pt = v.points["pt.fallen_tree"]
	t.eq(world.tile(st2.extra.overworld.world, pt.x, pt.z), "ROAD_OPEN")
	t.eq(b2.e.s[Q("home_news")], "Active")
	s.pick(st2, s.sheet(s.use(st2, "pt.notices")), "Survivors")
	s.talk(st2, "npc.lessa_ashwood")
	t.ok(b2.relics.whistle)
	s.pick(st2, s.talk(st2, "npc.toren_kestil"), "whistle")
	s.pick(st2, s.talk(st2, "npc.lessa_ashwood"), "Rebuild")
	b2.give("item.wood", 4)
	s.pick(st2, s.talk(st2, "npc.lessa_ashwood"), "4 wood")
	t.eq(b2.e.s[Q("home_again")], "Completed")
	t.eq(b2.standing["faction.hearth_council"].standing, 6)
	s.pick(st2, s.talk(st2, bind.GARETH), "travel with me")
	t.eq(#st2.party.members, 2)
	local st3 = s.reload(st2)
	t.eq(st3.party.members[2].name, "Gareth Ashwood")
end)

t.test("side quests and the survival contract", function()
	local st, b = s.new()
	s.use(st, "pt.notebook")
	s.pick(st, s.pick(st, s.talk(st, "npc.tavi_orrel"), "worried"), "I'll do it")
	s.pick(st, s.talk(st, "npc.tavi_orrel"), "notebook")
	t.eq(b.e.s[Q("tavi")], "Completed")
	local d = s.pick(st, s.talk(st, "npc.brenna_hollis"), "trade")
	t.ok(d.buy, "trade opens")
	local ate = false
	contracts.provide(st, "survival", {
		eat = function()
			ate = true
			return true
		end,
	})
	s.pick(st, s.sheet(s.use(st, "pt.first_camp")), "Eat")
	t.ok(ate and b.has("camp:eat"))
	t.eq(b.count("item.berries"), 6)
	contracts.emit(st, { kind = "survival.rested", who = "m1" })
	t.ok(b.has("camp:rest"))
	local j = st.extra.sheets.providers.journal()
	t.ok(#j.quests >= 3 and not j.sample)
end)

t.test("fighting Toren wins the relics", function()
	local st, b = s.new()
	for _, x in
		{ "rescued", "visit:loc.vw.asterisk", "met_resident", "settled", "news", "met:npc.lessa_ashwood" }
	do
		b.fact(x)
	end
	s.pick(st, s.talk(st, "npc.toren_kestil"), "force")
	s.play(st, 0.5)
	local a = st.extra.combat
	t.ok(a.active)
	local actions = require("../../shared/sim/combat/actions")
	actions.hurt(a, a.byId.toren_f, 500)
	actions.hurt(a, a.byId.scav_f, 500)
	s.play(st, 1)
	t.ok(b.relics.box)
end)

t.finish("quests_spec")
