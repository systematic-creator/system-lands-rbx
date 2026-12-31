--!strict
-- Daily routine templates by job (B045, spec 3.9).
-- Standard day: 06 wake, 08-17 work, 17-20 social, 21-06 home.
-- Guards work two shifts (06-18 and 18-06, new) and merchants trade 06-20.

local rng = require("../core/rng")

export type Phase = { from: number, to: number, activity: string }
export type Template = { id: string, phases: { Phase }, boundaries: { number } }

local schedules = {}

local function template(id: string, phases: { Phase }): Template
	local seen: { [number]: boolean } = {}
	local boundaries: { number } = {}
	for _, p in phases do
		if not seen[p.from] then
			seen[p.from] = true
			table.insert(boundaries, p.from)
		end
	end
	table.sort(boundaries)
	return { id = id, phases = phases, boundaries = boundaries }
end

local STANDARD = template("standard", {
	{ from = 0, to = 6, activity = "home" },
	{ from = 6, to = 8, activity = "home" },
	{ from = 8, to = 17, activity = "work" },
	{ from = 17, to = 20, activity = "social" },
	{ from = 20, to = 24, activity = "home" },
})

local MERCHANT = template("merchant", {
	{ from = 0, to = 6, activity = "home" },
	{ from = 6, to = 20, activity = "work" },
	{ from = 20, to = 21, activity = "social" },
	{ from = 21, to = 24, activity = "home" },
})

-- Guard shifts of 12 hours are (new); the spec names two shifts but no hours.
local GUARD_DAY = template("guard_day", {
	{ from = 0, to = 6, activity = "home" },
	{ from = 6, to = 18, activity = "work" },
	{ from = 18, to = 20, activity = "social" },
	{ from = 20, to = 24, activity = "home" },
})

local GUARD_NIGHT = template("guard_night", {
	{ from = 0, to = 6, activity = "work" },
	{ from = 6, to = 17, activity = "home" },
	{ from = 17, to = 18, activity = "social" },
	{ from = 18, to = 24, activity = "work" },
})

schedules.STANDARD = STANDARD
schedules.MERCHANT = MERCHANT
schedules.GUARD_DAY = GUARD_DAY
schedules.GUARD_NIGHT = GUARD_NIGHT
schedules.WAKE_HOUR = 6
schedules.TRADE_FROM = 6
schedules.TRADE_TO = 20

-- Main Profession Path per job (spec 4.7). Jobs with no entry earn no abstract steps.
local PROFESSION_PATH: { [string]: string } = {
	["job.farmer"] = "path.fieldkeeper.basic",
	["job.merchant"] = "path.trader.basic",
	["job.trader"] = "path.trader.basic",
	["job.builder"] = "path.builder.basic",
	["job.herbalist"] = "path.herbal.basic",
	["job.healer"] = "path.herbal.basic",
	["job.fisher"] = "path.angler.basic",
	["job.crafter"] = "path.crafter.basic",
	["job.hunter"] = "path.bushcraft.basic",
	["job.collector"] = "path.bushcraft.basic",
}
schedules.PROFESSION_PATH = PROFESSION_PATH

-- Pool a new job is drawn from after a life event (new list, from jobs in the data above).
schedules.JOB_POOL = table.freeze({
	"job.farmer",
	"job.builder",
	"job.merchant",
	"job.herbalist",
	"job.trader",
	"job.guard",
})

function schedules.kindFor(jobId: string?): string
	if jobId == "job.guard" then
		return "guard"
	elseif jobId == "job.merchant" or jobId == "job.trader" then
		return "merchant"
	end
	return "standard"
end

-- Deterministic guard shift from the person's stable ID.
function schedules.shiftFor(personId: string): string
	return if rng.hashString(personId) % 2 == 0 then "day" else "night"
end

function schedules.templateFor(jobId: string?, shift: string?): Template
	local kind = schedules.kindFor(jobId)
	if kind == "guard" then
		return if shift == "night" then GUARD_NIGHT else GUARD_DAY
	elseif kind == "merchant" then
		return MERCHANT
	end
	return STANDARD
end

function schedules.activityAt(tpl: Template, hour: number): string
	local h = math.floor(hour) % 24
	for _, p in tpl.phases do
		if h >= p.from and h < p.to then
			return p.activity
		end
	end
	return "home"
end

-- Merchants trade only 06-20 (spec 3.9); other jobs never trade abstractly.
function schedules.tradeOpen(jobId: string?, hour: number): boolean
	if schedules.kindFor(jobId) ~= "merchant" then
		return false
	end
	local h = math.floor(hour) % 24
	return h >= schedules.TRADE_FROM and h < schedules.TRADE_TO
end

function schedules.professionPath(jobId: string?): string?
	if jobId == nil then
		return nil
	end
	return PROFESSION_PATH[jobId]
end

return schedules
