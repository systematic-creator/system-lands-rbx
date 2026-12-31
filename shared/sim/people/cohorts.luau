--!strict
-- Cohorts for distant people (B049, spec 5.2 and 5.3).
-- A cohort groups abstract people who share a place and a daily routine, so a whole
-- group is addressed by one key instead of simulating each person in detail.

local schedules = require("../../data/schedules")

export type Member = { id: string, place: string, jobId: string?, shift: string? }
export type Cohort = { key: string, place: string, kind: string, members: { string } }
export type Cohorts = { [string]: Cohort }

local cohorts = {}

function cohorts.keyFor(person: Member): string
	local kind = schedules.kindFor(person.jobId)
	if kind == "guard" then
		kind = "guard_" .. (person.shift or schedules.shiftFor(person.id))
	end
	return person.place .. "|" .. kind
end

function cohorts.build(people: { Member }): Cohorts
	local out: Cohorts = {}
	for _, person in people do
		cohorts.add(out, person)
	end
	return out
end

function cohorts.add(map: Cohorts, person: Member): Cohort
	local key = cohorts.keyFor(person)
	local cohort = map[key]
	if not cohort then
		local kind = string.match(key, "|(.+)$") or "standard"
		cohort = { key = key, place = person.place, kind = kind, members = {} }
		map[key] = cohort
	end
	if not table.find(cohort.members, person.id) then
		table.insert(cohort.members, person.id)
		table.sort(cohort.members)
	end
	return cohort
end

function cohorts.remove(map: Cohorts, personId: string): string?
	for key, cohort in map do
		local idx = table.find(cohort.members, personId)
		if idx then
			table.remove(cohort.members, idx)
			if #cohort.members == 0 then
				map[key] = nil
			end
			return key
		end
	end
	return nil
end

function cohorts.cohortOf(map: Cohorts, personId: string): Cohort?
	for _, cohort in map do
		if table.find(cohort.members, personId) then
			return cohort
		end
	end
	return nil
end

function cohorts.count(map: Cohorts): number
	local n = 0
	for _ in map do
		n += 1
	end
	return n
end

function cohorts.people(map: Cohorts): number
	local n = 0
	for _, cohort in map do
		n += #cohort.members
	end
	return n
end

-- Save shape for the reserved payload key cohorts (spec 5.3): omitted people have no entry.
function cohorts.toSave(map: Cohorts): any
	local out: { [string]: any } = {}
	for key, cohort in map do
		out[key] = { p = cohort.place, k = cohort.kind, m = table.clone(cohort.members) }
	end
	return out
end

function cohorts.fromSave(saved: any): Cohorts
	local out: Cohorts = {}
	if type(saved) == "table" then
		for key, rec in saved do
			if type(rec) == "table" and type(rec.m) == "table" then
				local members: { string } = table.clone(rec.m)
				table.sort(members)
				out[key] = { key = key, place = rec.p or "", kind = rec.k or "standard", members = members }
			end
		end
	end
	return out
end

return cohorts
