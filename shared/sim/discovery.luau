--!strict
-- Shared party map (B028, spec 3.3). Only entering a cell explores it; camera panning never does.

local tune = require("../core/tune")
local tuning = require("../data/tuning")

export type Map = { [string]: number }

local discovery = {}

discovery.UNDISCOVERED = 0
discovery.RUMORED = 1
discovery.SEEN = 2
discovery.EXPLORED = 3

function discovery.get(m: Map, cx: number, cz: number): number
	return m[cx .. "_" .. cz] or 0
end

-- Raises a cell's state; never lowers it. Returns whether it changed.
function discovery.raise(m: Map, cx: number, cz: number, state: number): boolean
	local k = cx .. "_" .. cz
	if (m[k] or 0) >= state then
		return false
	end
	m[k] = state
	return true
end

function discovery.enter(m: Map, x: number, z: number): boolean
	return discovery.raise(m, math.floor(x / 32), math.floor(z / 32), discovery.EXPLORED)
end

function discovery.lookout(m: Map, cx: number, cz: number, width: number, height: number): number
	local r = tune.number(tuning, "lookout_radius")
	local n = 0
	for x = math.max(0, cx - r), math.min(width - 1, cx + r) do
		for z = math.max(0, cz - r), math.min(height - 1, cz + r) do
			if discovery.raise(m, x, z, discovery.SEEN) then
				n += 1
			end
		end
	end
	return n
end

function discovery.count(m: Map, state: number): number
	local n = 0
	for _, v in m do
		if v == state then
			n += 1
		end
	end
	return n
end

return discovery
