--!strict
-- Abstract-tier life for distant people (B045, spec 3.9, 5.2 and 3.2).
-- Routines and travel run as scheduled events, never per-step updates. All times are
-- simulation seconds; a paused clock simply never advances this world (D7), and the
-- result for a given simulated span does not depend on the speed it was run at.

local scheduler = require("../core/scheduler")
local rng = require("../core/rng")
local tune = require("../core/tune")
local tuning = require("../data/tuning")
local schedules = require("../data/schedules")
local clock = require("./time")

export type Person = {
	id: string,
	jobId: string?,
	household: string,
	adult: boolean,
	place: string,
	dest: string?,
	depart: number?,
	arrive: number?,
	shift: string,
	path: string?,
	steps: number,
}

export type World = {
	seed: number,
	stream: rng.Stream,
	sched: scheduler.Scheduler,
	people: { [string]: Person },
	now: number,
}

local abstract = {}

local DAY = tune.number(tuning, "day_seconds")
local HOUR = DAY / 24
-- Travel takes 300 simulation seconds per cell of distance (new).
abstract.SECONDS_PER_CELL = 300
-- Off-screen adults earn 2 steps per worked day, up to Tier III (spec 3.9).
abstract.STEPS_PER_DAY = 2
local STEP_THRESHOLDS = { 10, 30, 60, 100, 150 }
local TIER_III_STEPS = STEP_THRESHOLDS[3]

function abstract.tierForSteps(steps: number): number
	local tier = 0
	for i, need in STEP_THRESHOLDS do
		if steps >= need then
			tier = i
		end
	end
	return tier
end

function abstract.new(seed: number): World
	return {
		seed = seed,
		stream = rng.newStream(seed, "life"),
		sched = scheduler.new(),
		people = {},
		now = 0,
	}
end

local function nextBoundary(tpl: schedules.Template, now: number): number
	local cal = clock.calendar(now)
	for _, b in tpl.boundaries do
		if b > cal.hourExact + 1e-9 then
			return now + (b - cal.hourExact) * HOUR
		end
	end
	return now + (24 - cal.hourExact + tpl.boundaries[1]) * HOUR
end

local function scheduleRoutine(w: World, person: Person)
	local tpl = schedules.templateFor(person.jobId, person.shift)
	scheduler.schedule(w.sched, nextBoundary(tpl, w.now), "abstract_routine", { id = person.id })
end

function abstract.add(
	w: World,
	spec: {
		id: string,
		jobId: string?,
		household: string?,
		adult: boolean?,
		place: string,
		path: string?,
		steps: number?,
	}
): Person
	local person: Person = {
		id = spec.id,
		jobId = spec.jobId,
		household = spec.household or spec.id,
		adult = spec.adult ~= false,
		place = spec.place,
		shift = schedules.shiftFor(spec.id),
		path = spec.path or schedules.professionPath(spec.jobId),
		steps = spec.steps or 0,
	}
	w.people[person.id] = person
	scheduleRoutine(w, person)
	return person
end

function abstract.remove(w: World, personId: string): boolean
	if not w.people[personId] then
		return false
	end
	w.people[personId] = nil
	return true
end

function abstract.activityAt(w: World, person: Person, at: number?): string
	if person.dest ~= nil then
		return "travel"
	end
	local cal = clock.calendar(at or w.now)
	return schedules.activityAt(schedules.templateFor(person.jobId, person.shift), cal.hourExact)
end

function abstract.isTravelling(person: Person): boolean
	return person.dest ~= nil
end

-- Starts abstract travel to another place. Duration comes from the caller's distance
-- in cells unless given directly, varied by the life stream so the same seed and the
-- same departures always give the same arrival (spec 5.2). Vary is +/-10% (new).
function abstract.startTravel(
	w: World,
	personId: string,
	dest: string,
	opts: { cells: number?, seconds: number? }?
): boolean
	local person = w.people[personId]
	if not person or person.dest ~= nil or dest == person.place then
		return false
	end
	local base = if opts and opts.seconds
		then opts.seconds
		elseif opts and opts.cells then opts.cells * abstract.SECONDS_PER_CELL
		else abstract.SECONDS_PER_CELL
	local duration = base * (0.9 + 0.2 * rng.nextFloat(w.stream))
	person.dest = dest
	person.depart = w.now
	person.arrive = w.now + duration
	scheduler.schedule(w.sched, person.arrive, "abstract_arrive", { id = personId })
	return true
end

local function onRoutine(w: World, person: Person, at: number)
	local cal = clock.calendar(at)
	-- At the 06 wake boundary a finished worked day pays its steps (spec 3.9).
	if cal.hour == schedules.WAKE_HOUR and person.dest == nil then
		if person.adult and person.jobId ~= nil and person.path ~= nil and person.steps < TIER_III_STEPS then
			person.steps = math.min(TIER_III_STEPS, person.steps + abstract.STEPS_PER_DAY)
		end
	end
	local tpl = schedules.templateFor(person.jobId, person.shift)
	scheduler.schedule(w.sched, nextBoundary(tpl, at), "abstract_routine", { id = person.id })
end

local function onArrive(person: Person)
	if person.dest ~= nil then
		person.place = person.dest
	end
	person.dest = nil
	person.depart = nil
	person.arrive = nil
end

-- Advances to simulation time `to`, running every due event in order. Events are
-- handled at their own scheduled time, so chunk size and game speed cannot change
-- the outcome for the same simulated span.
function abstract.advanceTo(w: World, to: number)
	assert(to >= w.now, "abstract.advanceTo: time cannot go backwards")
	while true do
		local due = scheduler.popDue(w.sched, to)
		if #due == 0 then
			break
		end
		for _, entry in due do
			local payload = entry.payload
			local person = if payload and type(payload.id) == "string" then w.people[payload.id] else nil
			if person then
				if entry.kind == "abstract_routine" then
					onRoutine(w, person, entry.at)
				elseif entry.kind == "abstract_arrive" then
					onArrive(person)
				end
			end
		end
	end
	w.now = to
end

-- Drives the world from the world clock. Pause freezes everything (spec 3.2, D7):
-- a paused clock holds its elapsed time, so nothing here becomes due.
function abstract.drive(w: World, c: clock.Clock)
	if clock.isPaused(c) then
		return
	end
	abstract.advanceTo(w, c.elapsed)
end

local function sortedIds(w: World): { string }
	local ids: { string } = {}
	for id in w.people do
		table.insert(ids, id)
	end
	table.sort(ids)
	return ids
end

-- Compact save shape for the abstract people; rebuilt into live events on load.
function abstract.toSave(w: World): any
	local people: { any } = {}
	for _, id in sortedIds(w) do
		local p = w.people[id]
		table.insert(people, {
			id = p.id,
			jobId = p.jobId,
			household = p.household,
			adult = p.adult,
			place = p.place,
			dest = p.dest,
			arrive = p.arrive,
			path = p.path,
			steps = p.steps,
		})
	end
	return {
		now = w.now,
		stream = { state = w.stream.state, calls = w.stream.calls },
		people = people,
	}
end

function abstract.fromSave(seed: number, saved: any): World
	local w = abstract.new(seed)
	if type(saved) ~= "table" then
		return w
	end
	w.now = saved.now or 0
	if type(saved.stream) == "table" then
		w.stream =
			{ name = "life", state = saved.stream.state or w.stream.state, calls = saved.stream.calls or 0 }
	end
	for _, rec in saved.people or {} do
		local person: Person = {
			id = rec.id,
			jobId = rec.jobId,
			household = rec.household or rec.id,
			adult = rec.adult ~= false,
			place = rec.place,
			dest = rec.dest,
			arrive = rec.arrive,
			shift = schedules.shiftFor(rec.id),
			path = rec.path or schedules.professionPath(rec.jobId),
			steps = rec.steps or 0,
		}
		if person.dest ~= nil then
			person.depart = w.now
		end
		w.people[person.id] = person
		scheduleRoutine(w, person)
		if person.dest ~= nil and person.arrive ~= nil then
			scheduler.schedule(w.sched, math.max(person.arrive, w.now), "abstract_arrive", { id = person.id })
		end
	end
	return w
end

return abstract
