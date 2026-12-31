--!strict
-- The same play hook runs under Lune and on the server.
local Shared = if game then game:GetService("ReplicatedStorage"):WaitForChild("Shared") else nil
local scheduler = require(if Shared then Shared.core.scheduler else "../../shared/core/scheduler")
local abstract = require(if Shared then Shared.sim.abstract else "../../shared/sim/abstract")
local events = require(if Shared then Shared.sim.people.events else "../../shared/sim/people/events")
local cohorts = require(if Shared then Shared.sim.people.cohorts else "../../shared/sim/people/cohorts")
local generate = require(if Shared then Shared.sim.people.generate else "../../shared/sim/people/generate")
local life = require(if Shared then Shared.sim.family.life else "../../shared/sim/family/life")
local aging = require(if Shared then Shared.sim.family.aging else "../../shared/sim/family/aging")
local tuning = require(if Shared then Shared.data.tuning else "../../shared/data/tuning")
local DAY = tuning.day_seconds
local wiring = {}

-- §3.1 and §4.3 reserve the authored residents and seven fixed roles.
local function seedFamilies(p: any)
	local scale = p.header.settings.structure["setup.population"]
	local remaining = (if scale == 0.75 then 17 elseif scale == 1.5 then 33 else 22) - 7
	local index = 0
	while remaining > 0 do
		index += 1
		local key = "vw.family." .. index
		generate.household(p, key)
		local h = p.households[key]
		while #h.members > remaining do
			local id = table.remove(h.members)
			if p.unions[id] then
				p.unions[p.unions[id]], p.unions[id] = nil, nil
			end
			p.lineages[id] = nil
		end
		h.food = 1 -- (new) one food unit until household supplies are simulated
		remaining -= #h.members
	end
end

local function contact(p: any, id: string)
	local c = p.characters[id]
	if c and p.pending_life[id] then
		for _, change in events.onContact(p.pending_life, id, {}) do
			c[if change.k == "jobId" then "job" else change.k] = change.v
		end
	end
end

function wiring.install(st: any, realtime: (() -> number)?)
	local now = realtime or os.clock
	local w = st.extra.world
	local p = w.base
	local day = math.floor(st.clock.elapsed / DAY)
	local player = st.party.members[1].id
	p.player.controlled_id = player
	p.lineages[player] = p.lineages[player] or { age0 = 24, day0 = 0 }
	local rules = p.header.settings.rules
	local function syncAging()
		local enabled = rules["rule.player_aging"] ~= false
		local row = p.lineages[player]
		if enabled == (row.paused ~= nil) then
			rules["rule.player_aging"] = not enabled
			aging.setPlayerAging(p, day, enabled)
		end
	end
	syncAging()
	if st.extra.authored and not next(p.households) then
		seedFamilies(p)
	end

	local state = events.stateFromSave(p.life_events)
	-- (new) Drive one batch of up to 10 routines per step. A save drains
	-- remaining batches to the same simulation instant before encoding.
	local batches = {}
	local people = {}
	local owners = {}
	local saved = {}
	for _, rec in (p.life_events.abstract or {}).people or {} do
		saved[rec.id] = rec
	end
	local ids = {}
	local houses = {}
	local population = if st.extra.authored then 18 + 7 else 0
	local function register(id: string, key: string)
		local row = p.lineages[id]
		if id == player or not row or row.died then
			return
		end
		population += 1
		events.register(state, id, day)
		local batch = batches[#batches]
		if #ids % 10 == 0 then
			batch = abstract.new(w.seed)
			batch.now = st.clock.elapsed
			batch.stream = w.streams.life
			table.insert(batches, batch)
		end
		table.insert(ids, id)
		local person = saved[id]
		if not person then
			person = generate.person(w.seed, id, "")
			person.household = key
			person.place = p.households[key].home
			person.adult = aging.age(p, id, day) >= 18
		end
		local live = abstract.add(batch, person)
		if person.dest and person.arrive then
			live.dest, live.arrive, live.depart = person.dest, person.arrive, batch.now
			scheduler.schedule(batch.sched, person.arrive, "abstract_arrive", { id = id })
		end
		people[id], owners[id] = live, batch
		contact(p, id)
	end
	for key in p.households do
		table.insert(houses, key)
	end
	table.sort(houses)
	for _, key in houses do
		for _, id in p.households[key].members do
			register(id, key)
		end
	end
	table.sort(ids)
	table.insert(w.writers, function(save: any)
		save.life_events = events.stateToSave(state)
		if next(people) then
			for _, batch in batches do
				abstract.advanceTo(batch, st.clock.elapsed)
			end
			save.life_events.abstract =
				abstract.toSave({ people = people, now = st.clock.elapsed, stream = w.streams.life })
			save.cohorts = cohorts.toSave(cohorts.build(people))
		end
	end)

	local function families()
		for _, key in houses do
			local members = p.households[key].members
			for i = #members, 1, -1 do
				local id = members[i]
				local person = people[id]
				if person then
					if life.passing(p, key, id, day) then
						population -= 1
						abstract.remove(owners[id], id)
						people[id], owners[id] = nil, nil
						state.nextCheck[id], p.pending_life[id] = nil, nil
					else
						person.adult = aging.age(p, id, day) >= 18
					end
				end
			end
		end
		if day % 14 == 0 then
			for _, key in houses do
				local result = life.birth(p, key, day, population, 80)
				if result and result.kind == "birth" then
					register(result.person, key)
				end
			end
		end
	end

	-- Rebuild unfinished checks from their saved due days, including mid-batch loads.
	local due = {}
	local cursor = 1
	local function collect()
		table.clear(due)
		cursor = 1
		for _, id in ids do
			if people[id] and state.nextCheck[id] <= day then
				table.insert(due, id)
			end
		end
	end
	collect()
	local timer = scheduler.new()
	scheduler.schedule(timer, (day + 1) * DAY, "day")
	local index = 0
	local allowed = 0
	local function step()
		if st.clock.speed == 0 then
			return
		end
		syncAging()
		if #batches > 0 then
			index = index % #batches + 1
			local batch = batches[index]
			if batch.sched.entries[1] and batch.sched.entries[1].at <= st.clock.elapsed then
				abstract.drive(batch, st.clock)
			else
				batch.now = st.clock.elapsed
			end
		end
		while timer.entries[1].at <= st.clock.elapsed do
			scheduler.popDue(timer, st.clock.elapsed)
			day += 1
			if day % 7 == 0 then
				families()
				table.clear(ids)
				for id in people do
					table.insert(ids, id)
				end
				table.sort(ids)
			end
			collect()
			scheduler.schedule(timer, (day + 1) * DAY, "day")
		end
		local id = due[cursor]
		if id then
			local time = now()
			if time < allowed then
				return
			end
			allowed = time + 1 / 10
			cursor += 1
			events.runChecks(state, { people[id] }, state.nextCheck[id], w.streams.life, p.pending_life)
			contact(p, id)
		end
	end
	table.insert(st.hooks, step)
	return state
end
return wiring
