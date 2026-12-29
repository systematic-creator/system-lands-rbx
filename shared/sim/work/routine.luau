--!strict
-- Settlement work ranks and day schedules (B140, spec 3.23, D65). Pure model; B141 runs the jobs.

local d = require("../../data/autonomy")

local routine = {}
routine.DAY = d.schedules[1].day
local NEXT = { W = "F", F = "S", S = "W" }

function routine.defaults(): { [string]: number }
	local w = {}
	for _, j in d.jobs do
		w[j.id] = j.rank
	end
	return w
end

function routine.validDay(day: any): boolean
	return type(day) == "string" and #day == 24 and string.match(day, "^[WFS]+$") ~= nil
end

-- Cycles Off -> 1 -> 2 -> 3 -> 4 -> Off.
function routine.cycle(work: { [string]: number }, job: string)
	local n = (work[job] or 0) + 1
	local w: any = work
	w[job] = if n > 4 then nil else n
end

-- "W", "F" or "S" at an hour 0-23.
function routine.slot(day: string, hour: number): string
	local h = math.floor(hour) % 24
	return string.sub(day, h + 1, h + 1)
end

-- Cycles one 4-hour block (1-6).
function routine.cycleBlock(day: string, block: number): string
	local i = (block - 1) * 4
	return string.sub(day, 1, i) .. string.rep(NEXT[routine.slot(day, i)], 4) .. string.sub(day, i + 5)
end

-- Jobs in the order they are tried.
function routine.order(work: { [string]: number }): { string }
	local out = {}
	for rank = 1, 4 do
		for _, j in d.jobs do
			if work[j.id] == rank then
				table.insert(out, j.id)
			end
		end
	end
	return out
end

-- What to do now: ("work", job), ("free", nil) or ("sleep", nil). Work with nothing available is free time.
function routine.choose(
	work: { [string]: number },
	day: string,
	hour: number,
	available: (string) -> boolean
): (string, string?)
	local s = routine.slot(day, hour)
	if s == "S" then
		return "sleep", nil
	elseif s == "W" then
		for _, job in routine.order(work) do
			if available(job) then
				return "work", job
			end
		end
	end
	return "free", nil
end

return routine
