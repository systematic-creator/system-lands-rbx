--!strict
-- World clock, calendar and speed control (B008, spec 3.2).
-- `elapsed` is simulated seconds since the world began. The calendar starts at 07:00 on Spring 1, Year 1.

local tune = require("../core/tune")
local tuning = require("../data/tuning")

export type Clock = {
	elapsed: number,
	speed: number, -- 0 means paused
	resumeSpeed: number,
}

export type Calendar = {
	year: number,
	season: string,
	seasonIndex: number,
	day: number,
	hour: number,
	minute: number,
	hourExact: number,
	phase: string,
}

local clock = {}

local DAY = tune.number(tuning, "day_seconds")
local HOUR = DAY / 24
local SEASON_DAYS = tune.number(tuning, "season_days")
local START = tune.number(tuning, "start_hour") * HOUR

clock.SEASONS = table.freeze({ "Spring", "Summer", "Autumn", "Winter" })
clock.SPEEDS = table.freeze({ 1, tune.number(tuning, "speed_fast"), tune.number(tuning, "speed_fastest") })

function clock.new(elapsed: number?): Clock
	return { elapsed = elapsed or 0, speed = 1, resumeSpeed = 1 }
end

function clock.isValidSpeed(speed: number): boolean
	if speed == 0 or table.find(clock.SPEEDS, speed) then
		return true
	end
	return tune.boolean(tuning, "test_build") and speed == tune.number(tuning, "speed_test")
end

function clock.setSpeed(c: Clock, speed: number): boolean
	if not clock.isValidSpeed(speed) then
		return false
	end
	if speed == 0 then
		clock.pause(c)
	else
		c.speed = speed
		c.resumeSpeed = speed
	end
	return true
end

function clock.pause(c: Clock)
	if c.speed > 0 then
		c.resumeSpeed = c.speed
	end
	c.speed = 0
end

function clock.resume(c: Clock)
	c.speed = c.resumeSpeed
end

function clock.togglePause(c: Clock)
	if c.speed == 0 then
		clock.resume(c)
	else
		clock.pause(c)
	end
end

function clock.isPaused(c: Clock): boolean
	return c.speed == 0
end

-- Combat starting drops time to 1x (D64). The player may raise it again during the fight.
-- A paused clock stays paused and resumes at 1x.
function clock.forceNormal(c: Clock)
	c.resumeSpeed = 1
	if c.speed > 0 then
		c.speed = 1
	end
end

-- How many fixed simulation steps one real fixed step produces.
function clock.stepsPerTick(c: Clock): number
	return c.speed
end

function clock.advance(c: Clock, dt: number)
	if c.speed > 0 and dt > 0 then
		c.elapsed += dt
	end
end

function clock.phaseAt(hour: number): string
	if hour < tune.number(tuning, "dawn_hour") or hour >= tune.number(tuning, "night_hour") then
		return "Night"
	elseif hour < tune.number(tuning, "day_hour") then
		return "Dawn"
	elseif hour < tune.number(tuning, "dusk_hour") then
		return "Day"
	end
	return "Dusk"
end

function clock.calendar(elapsed: number): Calendar
	local total = START + elapsed
	local dayIndex = math.floor(total / DAY)
	local inDay = total - dayIndex * DAY
	local hourExact = inDay / HOUR
	local hour = math.floor(hourExact)
	local seasonCount = math.floor(dayIndex / SEASON_DAYS)
	local seasonIndex = seasonCount % 4 + 1
	return {
		year = math.floor(seasonCount / 4) + 1,
		season = clock.SEASONS[seasonIndex],
		seasonIndex = seasonIndex,
		day = dayIndex % SEASON_DAYS + 1,
		hour = hour,
		minute = math.floor((hourExact - hour) * 60 + 1e-6) % 60,
		hourExact = hourExact,
		phase = clock.phaseAt(hourExact),
	}
end

-- "Spring 3, Year 1 — Dusk"
function clock.label(elapsed: number): string
	local cal = clock.calendar(elapsed)
	return string.format("%s %d, Year %d — %s", cal.season, cal.day, cal.year, cal.phase)
end

return clock
