--!strict
-- Error boundaries and a bounded error log. One failing system must not stop the session.

export type Entry = { system: string, message: string, count: number, at: number }
export type Breaker = { streak: number, tripped: boolean, until_: number }
export type Guard = {
	entries: { Entry },
	breakers: { [string]: Breaker },
	total: number,
	version: number,
	clock: () -> number,
	sink: ((entry: Entry) -> ())?,
}

local guard = {}
guard.MAX_ENTRIES = 20
guard.MAX_LENGTH = 240
guard.TRIP_AFTER = 20 -- consecutive failures before a system rests
guard.REST_SECONDS = 5

function guard.new(clock: (() -> number)?): Guard
	return { entries = {}, breakers = {}, total = 0, version = 0, clock = clock or os.clock, sink = nil }
end

function guard.record(g: Guard, system: string, err: any): Entry
	local message = string.sub(tostring(err), 1, guard.MAX_LENGTH)
	g.total += 1
	g.version += 1
	for i, e in g.entries do
		if e.system == system and e.message == message then
			e.count += 1
			e.at = g.clock()
			table.remove(g.entries, i)
			table.insert(g.entries, e)
			return e
		end
	end
	local e = { system = system, message = message, count = 1, at = g.clock() }
	table.insert(g.entries, e)
	if #g.entries > guard.MAX_ENTRIES then
		table.remove(g.entries, 1)
	end
	if g.sink then
		pcall(g.sink, e)
	end
	return e
end

-- Runs fn and swallows its error. Returns whether it succeeded.
function guard.call(g: Guard, system: string, fn: (...any) -> ...any, ...: any): boolean
	local ok, err = pcall(fn, ...)
	if not ok then
		guard.record(g, system, err)
	end
	return ok
end

-- Like call, for per-frame work: a system that keeps failing rests for a while.
function guard.frame(g: Guard, system: string, fn: (...any) -> ...any, ...: any): boolean
	local b = g.breakers[system]
	if b and b.tripped then
		if g.clock() < b.until_ then
			return false
		end
		b.tripped = false
		b.streak = guard.TRIP_AFTER - 1
	end
	local ok, err = pcall(fn, ...)
	if ok then
		if b then
			b.streak = 0
		end
		return true
	end
	guard.record(g, system, err)
	if not b then
		b = { streak = 0, tripped = false, until_ = 0 }
		g.breakers[system] = b
	end
	local br = b :: Breaker
	br.streak += 1
	if br.streak >= guard.TRIP_AFTER then
		br.tripped = true
		br.until_ = g.clock() + guard.REST_SECONDS
	end
	return false
end

function guard.reset(g: Guard)
	table.clear(g.breakers)
end

function guard.lines(g: Guard, limit: number?): { string }
	local out = {}
	for i = #g.entries, math.max(1, #g.entries - (limit or guard.MAX_ENTRIES) + 1), -1 do
		local e = g.entries[i]
		table.insert(
			out,
			string.format(
				"[%s] %s%s",
				e.system,
				e.message,
				if e.count > 1 then " (x" .. e.count .. ")" else ""
			)
		)
	end
	return out
end

return guard
