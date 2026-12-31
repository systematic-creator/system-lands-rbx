--!strict
local t = require("./harness")
local f = require("./fixture")
local cohorts = require("../../shared/sim/people/cohorts")
local events = require("../../shared/sim/people/events")
local rng = require("../../shared/core/rng")
local codec = require("../../shared/save/codec")
local schema = require("../../shared/schema/save")
local serialize = require("../../shared/save/serialize")

-- Seed 649 makes the first life check lose a job; seed 643 makes it a minor injury.
local HARM_SEED = 649
local INJURY_SEED = 643

local function stub(id: string, household: string?): any
	return { id = id, household = household or id, jobId = "job.farmer", home = "loc.one" }
end

t.test("cohorts group distant people by place and routine", function()
	local map = cohorts.build({
		{ id = "npc.b", place = "loc.one", jobId = "job.farmer" },
		{ id = "npc.a", place = "loc.one", jobId = "job.farmer" },
		{ id = "npc.c", place = "loc.one", jobId = "job.merchant" },
		{ id = "npc.d", place = "loc.two", jobId = "job.farmer" },
	})
	t.eq(cohorts.count(map), 3)
	t.eq(cohorts.people(map), 4)
	local cohort = cohorts.cohortOf(map, "npc.a")
	t.ok(cohort)
	t.listEq(cohort.members, { "npc.a", "npc.b" })
	t.eq(cohort.place, "loc.one")
	t.eq(cohort.kind, "standard")
	t.eq(cohorts.remove(map, "npc.a"), cohort.key)
	t.listEq(cohorts.cohortOf(map, "npc.b").members, { "npc.b" })
	t.eq(cohorts.remove(map, "npc.zzz"), nil)
end)

t.test("pending changes wait and apply on first contact", function()
	local queue = events.newQueue()
	events.enqueue(queue, "npc.a", { k = "jobId", v = "job.builder" })
	events.enqueue(queue, "npc.a", { k = "injury", v = "minor" })
	events.enqueue(queue, "npc.b", { k = "jobId" })
	t.eq(events.pendingCount(queue, "npc.a"), 2)
	local record: { [string]: any } = { jobId = "job.farmer" }
	t.eq(#events.onContact(queue, "npc.a", record, "knocked"), 0)
	t.eq(events.pendingCount(queue, "npc.a"), 2)
	local applied = events.onContact(queue, "npc.a", record, "inspected")
	t.eq(#applied, 2)
	t.eq(record.jobId, "job.builder")
	t.eq(record.injury, "minor")
	t.eq(events.pendingCount(queue, "npc.a"), 0)
	t.eq(#events.onContact(queue, "npc.a", record, "met"), 0)
	local other: { [string]: any } = { jobId = "job.farmer" }
	events.onContact(queue, "npc.b", other, "fought")
	t.eq(other.jobId, nil)
end)

t.test("life checks run every 5 days at 10 percent", function()
	local state = events.newState()
	local person = stub("npc.x")
	events.register(state, person.id, 0)
	local stream = rng.newStream(HARM_SEED, "life")
	t.eq(#events.runChecks(state, { person }, 4, stream), 0)
	t.eq(stream.calls, 0)
	local made = events.runChecks(state, { person }, 5, stream)
	t.eq(#made, 1)
	t.eq(made[1].kind, "job_loss")
	t.eq(made[1].day, 5)
	t.ok(made[1].harmful)
	t.eq(person.jobId, nil)
	t.eq(state.nextCheck["npc.x"], 10)
	t.eq(state.householdHarm["npc.x"], 5)
end)

t.test("no household gets two harmful events within 14 days", function()
	local state = events.newState()
	state.householdHarm["hh1"] = 5
	local person = stub("npc.x", "hh1")
	events.register(state, person.id, 5)
	local stream = rng.newStream(HARM_SEED, "life")
	-- The same seed loses a job above; inside the cooldown it is suppressed.
	t.eq(#events.runChecks(state, { person }, 10, stream), 0)
	t.eq(person.jobId, "job.farmer")
	state.householdHarm["hh1"] = 5
	local person2 = stub("npc.y", "hh1")
	events.register(state, person2.id, 14)
	local stream2 = rng.newStream(INJURY_SEED, "life")
	local made = events.runChecks(state, { person2 }, 19, stream2)
	t.eq(#made, 1)
	t.eq(made[1].kind, "minor_injury")
	t.eq(person2.injury, "minor")
end)

t.test("life events queue pending changes for when the person is met", function()
	local state = events.newState()
	local queue = events.newQueue()
	local person = stub("npc.x")
	events.register(state, person.id, 0)
	local stream = rng.newStream(INJURY_SEED, "life")
	events.runChecks(state, { person }, 5, stream, queue)
	t.eq(events.pendingCount(queue, "npc.x"), 1)
	local record: { [string]: any } = { jobId = "job.farmer" }
	events.onContact(queue, "npc.x", record, "affected")
	t.eq(record.injury, "minor")
end)

t.test("chunked and single life-check runs agree", function()
	local function run(chunked: boolean): (any, any, number)
		local state = events.newState()
		local queue = events.newQueue()
		local people = { stub("npc.a", "hh1"), stub("npc.b", "hh2"), stub("npc.c", "hh1") }
		for _, p in people do
			events.register(state, p.id, 0)
		end
		local stream = rng.newStream(1234, "life")
		if chunked then
			for d = 5, 40, 5 do
				events.runChecks(state, people, d, stream, queue)
			end
		else
			events.runChecks(state, people, 40, stream, queue)
		end
		return state, queue, stream.calls
	end
	local s1, q1, c1 = run(true)
	local s2, q2, c2 = run(false)
	t.eq(c1, c2)
	t.eq(#s1.recent, #s2.recent)
	t.eq(codec.encode(events.stateToSave(s1)), codec.encode(events.stateToSave(s2)))
	t.eq(codec.encode(events.queueToSave(q1)), codec.encode(events.queueToSave(q2)))
end)

t.test("cohorts, pending and life events survive a save round trip", function()
	local map = cohorts.build({
		{ id = "npc.a", place = "loc.one", jobId = "job.farmer" },
		{ id = "npc.b", place = "loc.one", jobId = "job.guard" },
	})
	local queue = events.newQueue()
	events.enqueue(queue, "npc.a", { k = "injury", v = "minor" })
	local state = events.newState()
	state.householdHarm["hh1"] = 9
	table.insert(
		state.recent,
		{ person = "npc.a", household = "hh1", day = 9, kind = "minor_injury", harmful = true }
	)

	local savedCohorts = codec.decode(codec.encode(cohorts.toSave(map)))
	local backMap = cohorts.fromSave(savedCohorts)
	t.eq(cohorts.count(backMap), cohorts.count(map))
	t.eq(cohorts.people(backMap), 2)
	local savedQueue = codec.decode(codec.encode(events.queueToSave(queue)))
	t.eq(events.pendingCount(events.queueFromSave(savedQueue), "npc.a"), 1)
	local savedState = codec.decode(codec.encode(events.stateToSave(state)))
	t.eq(events.stateFromSave(savedState).householdHarm["hh1"], 9)

	local st, w = f.world()
	w.base.cohorts = cohorts.toSave(map)
	w.base.pending_life = events.queueToSave(queue)
	w.base.life_events = events.stateToSave(state)
	local payload = serialize.write(st)
	local ok, why = schema.validate(payload, f.index)
	t.ok(ok, why)
	local text = codec.encode(payload)
	local decoded = codec.decode(text)
	t.eq(decoded.pending_life["npc.a"][1].v, "minor")
	local bad = f.payload()
	bad.cohorts = { ["loc.one|standard"] = { m = { 3 } } }
	t.ok(not schema.validate(bad, f.index), "numeric cohort member rejected")
end)

t.finish("cohorts_spec")
