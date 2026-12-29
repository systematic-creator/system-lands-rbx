--!strict
local t = require("./harness")
local s = require("./story")
local d = require("../../shared/data/autonomy")
local r = require("../../shared/sim/work/routine")
local contracts = require("../../shared/api/contracts")

t.test("schedules", function()
	for _, x in d.schedules do
		t.ok(r.validDay(x.day), x.id)
	end
	t.ok(not r.validDay("W"))
	t.eq(r.slot(r.DAY, 5), "S")
	t.eq(r.slot(r.DAY, 6), "F")
	t.eq(r.slot(r.DAY, 8), "W")
	t.eq(r.slot(r.DAY, 16), "W")
	t.eq(r.slot(r.DAY, 17), "F")
	t.eq(r.slot(r.DAY, 22), "S")
	t.eq(string.sub(r.cycleBlock(r.DAY, 3), 9, 12), "FFFF")
	t.eq(#r.cycleBlock(r.DAY, 6), 24)
end)
t.test("ranks", function()
	local w = {}
	for i = 1, 4 do
		r.cycle(w, "cook")
		t.eq(w.cook, i)
	end
	r.cycle(w, "cook")
	t.eq(w.cook, nil)
	t.listEq(r.order({ rest = 1, craft = 2, gather = 2 }), { "rest", "gather", "craft" })
end)
t.test("choosing", function()
	local w = { gather = 1, cook = 2 }
	local mode, job = r.choose(w, r.DAY, 10, function(j)
		return j == "cook"
	end)
	t.eq(mode, "work")
	t.eq(job, "cook")
	t.eq((r.choose(w, r.DAY, 10, function()
		return false
	end)), "free")
	t.eq((r.choose(w, r.DAY, 23, function()
		return true
	end)), "sleep")
end)
t.test("settlement plan feeds the jobs provider", function()
	local st, b = s.new()
	local id = "npc.tavi_orrel"
	t.ok(b.join(id))
	local api = st.extra.autonomy
	s.at(st, 16 * 32 + 16, 6 * 32 + 16)
	st.clock.elapsed = 150 -- 10:00
	t.eq(api.plan(id), nil)
	s.cmd(st, { type = "Behavior", member = id, op = "on" })
	t.eq((api.plan(id)), "free")
	local ran = nil
	contracts.provide(st, "jobs", {
		available = function(_, job)
			return job == "craft"
		end,
		run = function(who, mode, job)
			if who == id then
				ran = tostring(mode) .. ":" .. tostring(job)
			end
		end,
	})
	s.play(st, 0.6)
	t.eq(ran, "work:craft")
	t.ok(st.extra.sheets.providers.behavior(id).live)
	local st2 = s.reload(st)
	t.ok(st2.extra.autonomy.get(id).on)
	st.party.byId[id].mover.x = 12 * 32 + 16
	st.party.byId[id].mover.z = 3 * 32 + 16
	t.eq(api.plan(id), nil)
end)
t.finish("routine_spec")
