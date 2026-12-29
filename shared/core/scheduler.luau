--!strict
-- One event scheduler for slower simulation work (B003, spec 5.2).
-- Times are simulation seconds supplied by the caller. Events run in time order, then insertion order.

export type Scheduled = {
	id: number,
	at: number,
	seq: number,
	kind: string,
	payload: { [string]: any }?,
	cancelled: boolean,
}

export type Scheduler = {
	nextId: number,
	seq: number,
	entries: { Scheduled },
}

local scheduler = {}

function scheduler.new(): Scheduler
	return { nextId = 1, seq = 0, entries = {} }
end

local function before(a: Scheduled, b: Scheduled): boolean
	if a.at ~= b.at then
		return a.at < b.at
	end
	return a.seq < b.seq
end

-- Schedules `kind` to run at simulation time `at`. Returns an ID that can cancel it.
function scheduler.schedule(s: Scheduler, at: number, kind: string, payload: { [string]: any }?): number
	assert(at == at and at < math.huge, "scheduler.schedule: time must be finite")
	local id = s.nextId
	s.nextId += 1
	s.seq += 1
	local entry: Scheduled =
		{ id = id, at = at, seq = s.seq, kind = kind, payload = payload, cancelled = false }
	-- Insert in sorted position (stable for equal times).
	local index = #s.entries + 1
	while index > 1 and before(entry, s.entries[index - 1]) do
		s.entries[index] = s.entries[index - 1]
		index -= 1
	end
	s.entries[index] = entry
	return id
end

function scheduler.cancel(s: Scheduler, id: number): boolean
	for _, entry in s.entries do
		if entry.id == id and not entry.cancelled then
			entry.cancelled = true
			return true
		end
	end
	return false
end

-- Removes and returns every event due at or before `now`, in order. Cancelled events are skipped.
function scheduler.popDue(s: Scheduler, now: number): { Scheduled }
	local due: { Scheduled } = {}
	while #s.entries > 0 and s.entries[1].at <= now do
		local entry = table.remove(s.entries, 1) :: Scheduled
		if not entry.cancelled then
			table.insert(due, entry)
		end
	end
	return due
end

function scheduler.pending(s: Scheduler): number
	local count = 0
	for _, entry in s.entries do
		if not entry.cancelled then
			count += 1
		end
	end
	return count
end

return scheduler
