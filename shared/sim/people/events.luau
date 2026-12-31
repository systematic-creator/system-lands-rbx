--!strict
-- Life checks and the pending-changes queue for distant people (B049, spec 3.9 and 5.3).
-- Life checks run every 5 days per person: 10% chance of one event. Changes for a person
-- who has no detailed record yet wait in the queue and are applied on first contact.

local rng = require("../../core/rng")
local schedules = require("../../data/schedules")

export type Change = { k: string, v: any }
export type Record = { person: string, household: string, day: number, kind: string, harmful: boolean }
export type State = {
	nextCheck: { [string]: number },
	householdHarm: { [string]: number },
	recent: { Record },
}
export type Queue = { [string]: { Change } }
export type Stub = {
	id: string,
	household: string,
	jobId: string?,
	home: string?,
	injury: string?,
	homeLost: boolean?,
}

local events = {}

events.CHECK_EVERY_DAYS = 5
events.EVENT_CHANCE = 0.10
events.HARM_COOLDOWN_DAYS = 14
events.RECENT_KEEP = 8 -- spec 3.9 data note: life events keep 8 major at most
events.KINDS = table.freeze({ "job_loss", "new_job", "minor_injury", "home_loss" })
events.CONTACT_KINDS = table.freeze({ "met", "inspected", "fought", "affected" })

local HARMFUL: { [string]: boolean } = { job_loss = true, minor_injury = true, home_loss = true }

function events.isHarmful(kind: string): boolean
	return HARMFUL[kind] == true
end

function events.newState(): State
	return { nextCheck = {}, householdHarm = {}, recent = {} }
end

function events.newQueue(): Queue
	return {}
end

-- The first check is 5 days after registration, then every 5 days (spec 3.9).
function events.register(state: State, personId: string, day: number)
	if state.nextCheck[personId] == nil then
		state.nextCheck[personId] = day + events.CHECK_EVERY_DAYS
	end
end

function events.enqueue(queue: Queue, personId: string, change: Change)
	local list = queue[personId]
	if not list then
		list = {}
		queue[personId] = list
	end
	table.insert(list, { k = change.k, v = change.v })
end

function events.pendingCount(queue: Queue, personId: string): number
	local list = queue[personId]
	return if list then #list else 0
end

-- Applies every queued change to a detailed record, in queue order, and clears the queue.
-- Contact kinds are met, inspected, fought and affected (spec 3.9); any of them drains it.
function events.onContact(
	queue: Queue,
	personId: string,
	record: { [string]: any },
	kind: string?
): { Change }
	if kind ~= nil and not table.find(events.CONTACT_KINDS, kind) then
		return {}
	end
	local list = queue[personId]
	if not list then
		return {}
	end
	queue[personId] = nil
	local applied: { Change } = {}
	for _, change in list do
		record[change.k] = change.v
		table.insert(applied, change)
	end
	return applied
end

local function changesFor(kind: string, newJob: string?): { Change }
	if kind == "job_loss" then
		return { { k = "jobId" } }
	elseif kind == "new_job" then
		return { { k = "jobId", v = newJob } }
	elseif kind == "minor_injury" then
		return { { k = "injury", v = "minor" } }
	end
	return { { k = "home" }, { k = "homeLost", v = true } }
end

function events.applyToStub(person: Stub, kind: string, newJob: string?)
	for _, change in changesFor(kind, newJob) do
		(person :: { [string]: any })[change.k] = change.v
	end
end

-- Runs every check due at or before `day`, in stable person order so the result does
-- not depend on how the caller chunks time. Returns the events that happened.
function events.runChecks(
	state: State,
	people: { Stub },
	day: number,
	stream: rng.Stream,
	queue: Queue?
): { Record }
	for _, person in people do
		events.register(state, person.id, day)
	end
	-- Every due check in day then person order, so chunking time cannot reorder draws.
	local due: { { person: Stub, day: number } } = {}
	for _, person in people do
		local checkDay = state.nextCheck[person.id]
		while checkDay <= day do
			table.insert(due, { person = person, day = checkDay })
			checkDay += events.CHECK_EVERY_DAYS
		end
		state.nextCheck[person.id] = checkDay
	end
	table.sort(due, function(a, b)
		if a.day ~= b.day then
			return a.day < b.day
		end
		return a.person.id < b.person.id
	end)
	local made: { Record } = {}
	for _, item in due do
		local person = item.person
		local checkDay = item.day
		do
			if rng.nextFloat(stream) >= events.EVENT_CHANCE then
				continue
			end
			local kind = events.KINDS[rng.nextInt(stream, 1, #events.KINDS)]
			local harmful = events.isHarmful(kind)
			if harmful then
				local last = state.householdHarm[person.household]
				-- No household gets two harmful events within 14 days (spec 3.9).
				if last ~= nil and checkDay - last < events.HARM_COOLDOWN_DAYS then
					continue
				end
			end
			local newJob: string? = nil
			if kind == "new_job" then
				local pool = schedules.JOB_POOL
				newJob = pool[rng.nextInt(stream, 1, #pool)]
				if newJob == person.jobId then
					-- Step to the next pooled job instead of drawing again (new).
					local idx = table.find(pool, newJob) or 1
					newJob = pool[idx % #pool + 1]
				end
			end
			events.applyToStub(person, kind, newJob)
			if queue then
				for _, change in changesFor(kind, newJob) do
					events.enqueue(queue, person.id, change)
				end
			end
			if harmful then
				state.householdHarm[person.household] = checkDay
			end
			local record: Record = {
				person = person.id,
				household = person.household,
				day = checkDay,
				kind = kind,
				harmful = harmful,
			}
			table.insert(state.recent, record)
			while #state.recent > events.RECENT_KEEP do
				table.remove(state.recent, 1)
			end
			table.insert(made, record)
		end
	end
	return made
end

local function copyChanges(list: { Change }?): { Change }
	local out: { Change } = {}
	for _, c in list or {} do
		table.insert(out, { k = c.k, v = c.v })
	end
	return out
end

-- Save shapes for the reserved payload keys life_events and pending_life (spec 5.3).
function events.stateToSave(state: State): any
	local recent: { any } = {}
	for _, r in state.recent do
		table.insert(
			recent,
			{ person = r.person, household = r.household, day = r.day, kind = r.kind, harmful = r.harmful }
		)
	end
	return {
		nextCheck = table.clone(state.nextCheck),
		householdHarm = table.clone(state.householdHarm),
		recent = recent,
	}
end

function events.stateFromSave(saved: any): State
	local state = events.newState()
	if type(saved) == "table" then
		for id, d in saved.nextCheck or {} do
			state.nextCheck[id] = d
		end
		for id, d in saved.householdHarm or {} do
			state.householdHarm[id] = d
		end
		for _, r in saved.recent or {} do
			table.insert(state.recent, {
				person = r.person,
				household = r.household,
				day = r.day,
				kind = r.kind,
				harmful = r.harmful == true,
			})
		end
	end
	return state
end

function events.queueToSave(queue: Queue): any
	local out: { [string]: any } = {}
	for id, list in queue do
		if #list > 0 then
			out[id] = copyChanges(list)
		end
	end
	return out
end

function events.queueFromSave(saved: any): Queue
	local queue = events.newQueue()
	if type(saved) == "table" then
		for id, list in saved do
			if type(list) == "table" and #list > 0 then
				queue[id] = copyChanges(list)
			end
		end
	end
	return queue
end

return events
