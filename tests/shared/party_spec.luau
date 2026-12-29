--!strict
local t = require("./harness")
local s = require("./story")
local core = require("../../shared/sim/recruit/core")
local people = require("../../shared/data/people")
local contracts = require("../../shared/api/contracts")

t.test("scores and routes", function()
	t.eq(core.score({ -2, -1, -1 }, { 2 }, 5), 0)
	t.eq(core.band(-1), "Unwilling")
	t.eq(core.band(1), "Open")
	t.eq(core.band(2), "Eager")
	local ctx = { facts = {}, day = 0 }
	t.eq(#core.routes(people.byId["npc.alis_merret"], ctx), 0)
	t.eq(#core.routes(people.byId["npc.tomas_orrel"], ctx), 0)
	t.eq(#core.routes(people.byId["npc.pell_durn"], ctx), 0)
	t.eq(core.routes(people.byId["npc.pell_durn"], { facts = {}, day = 14 })[1], "invite")
	t.eq(#core.routes({ age = 12, recruit = { route = "score" } }, ctx), 0)
	t.ok(
		core.persuade(true, true, 0)
			and not core.persuade(true, false, 0)
			and not core.persuade(false, true, 9)
	)
end)

t.test("recruiting, the cap and Leadership once", function()
	local st, b = s.new()
	local grants = 0
	contracts.listen(st, function(e)
		if e.kind == "party.leadership" then
			grants += 1
		end
	end)
	b.fact("done:quest.vw.tavi")
	s.pick(st, s.talk(st, "npc.tavi_orrel"), "travel with me")
	t.eq(#st.party.members, 2)
	s.pick(st, s.pick(st, s.talk(st, "npc.sava_assel"), "travel with me"), "carry timber")
	t.eq(#st.party.members, 2)
	s.pick(st, s.talk(st, "npc.edda_orrel"), "for a day")
	t.eq(#st.party.members, 3)
	t.ok(not b.join("npc.esi_merret"))
	t.eq(grants, 1)
	s.cmd(st, { type = "SetControl", member = "npc.edda_orrel" })
	b.crew["npc.edda_orrel"].ends = 0
	s.play(st, 1)
	t.eq(#st.party.members, 2)
	t.eq(st.party.controlled, "m1")
	s.pick(st, s.talk(st, "npc.tavi_orrel"), "part ways")
	t.eq(#st.party.members, 1)
	s.reload(st)
end)

t.test("hiring Marn", function()
	local st, b = s.new()
	s.pick(st, s.pick(st, s.talk(st, "npc.marn_vey"), "hand"), "I'll do it")
	s.use(st, "pt.marn_tree")
	b.earn(10, "test")
	s.pick(st, s.talk(st, "npc.marn_vey"), "Hire")
	t.eq(b.purse().tallies, 0)
	t.ok(st.extra.combat.byId["npc.marn_vey"].shield)
end)

t.finish("party_spec")
