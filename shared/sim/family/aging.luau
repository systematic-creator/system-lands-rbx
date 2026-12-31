--!strict
local rng = require("../../core/rng")
local aging = {}

function aging.stage(age: number): string
	return if age < 18 then "Child" elseif age < 50 then "Adult" else "Elder"
end

local function pausedSince(p: any, row: any): number?
	if p.header.settings.rules["rule.player_aging"] == false then
		return row.paused or row.day0
	end
	return nil
end

function aging.age(p: any, id: string, day: number): number
	local row = p.lineages[id]
	local player = id == p.player.controlled_id
	local paused = if player then pausedSince(p, row) else nil
	local elapsed = math.max(0, (row.died or paused or day) - row.day0)
	return row.age0 + math.floor(elapsed / (if player then 14 else 7))
end

-- Shift the anchor by the whole pause, preserving partial years.
function aging.setPlayerAging(p: any, day: number, enabled: boolean)
	local row = p.lineages[p.player.controlled_id]
	local paused = pausedSince(p, row)
	if enabled and paused then
		row.day0 += day - paused
		row.paused = nil
	elseif not enabled then
		row.paused = paused or day
	end
	p.header.settings.rules["rule.player_aging"] = enabled
end

function aging.passingAge(seed: number, id: string): number
	return rng.nextInt(rng.newStream(seed, "passing.v1." .. id), 60, 72)
end
return aging
