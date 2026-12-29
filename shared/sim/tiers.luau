--!strict
-- Simulation tiers and rig caps (B035, spec 5.2).

local tune = require("../core/tune")
local tuning = require("../data/tuning")

export type Actor = { id: string, rank: number, dist: number, cellDist: number, pinned: boolean? }

local tiers = {}

tiers.RANK = { party = 1, engaged = 2, interacting = 3, civilian = 4, ambient = 5 } :: { [string]: number }
local FULL, REDUCED = tune.number(tuning, "rig_cap_full"), tune.number(tuning, "rig_cap_reduced")

-- Assigns "full", "reduced" or "abstract" to every actor.
function tiers.assign(list: { Actor }): { [string]: string }
	local sorted = table.clone(list)
	table.sort(sorted, function(a, b)
		if (a.pinned == true) ~= (b.pinned == true) then
			return a.pinned == true
		elseif a.rank ~= b.rank then
			return a.rank < b.rank
		elseif a.dist ~= b.dist then
			return a.dist < b.dist
		end
		return a.id < b.id
	end)
	local out = {}
	local full, reduced = 0, 0
	for _, a in sorted do
		if (a.pinned or a.cellDist <= 1) and full < FULL then
			full += 1
			out[a.id] = "full"
		elseif a.cellDist <= 2 and reduced < REDUCED then
			reduced += 1
			out[a.id] = "reduced"
		else
			out[a.id] = "abstract"
		end
	end
	return out
end

-- Whether an actor updates on this 10 Hz tick. `slot` staggers actors.
function tiers.due(tier: string, tick: number, slot: number, priority: boolean): boolean
	if tier == "full" then
		return priority or (tick + slot) % 2 == 0
	elseif tier == "reduced" then
		return (tick + slot) % 5 == 0
	end
	return false
end

return tiers
