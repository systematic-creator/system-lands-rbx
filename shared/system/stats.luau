--!strict
-- Effective stats and derived values (B030, spec 3.4 and 3.10).

local tune = require("../core/tune")
local tuning = require("../data/tuning")
local data = require("../data/stats")

export type Block = { [string]: number }

local stats = {}
stats.ORDER = data.order

local function n(k: string): number
	return tune.number(tuning, k)
end

function stats.round(x: number): number
	return math.floor(x + 0.5)
end

function stats.base(): Block
	local b = {}
	for _, id in data.order do
		b[id] = n("stat_base")
	end
	return b
end

-- K(x) = x - 5 up to 15, then 10 + (x - 15) / 2, with x at least 1.
function stats.k(x: number): number
	x = math.max(1, x)
	return if x <= 15 then x - 5 else 10 + (x - 15) / 2
end

function stats.get(b: Block, id: string): number
	return b[id] or n("stat_base")
end

function stats.kOf(b: Block, id: string): number
	return stats.k(stats.get(b, id))
end

-- Effective = base + allocated + Path bonus (capped, overflow becomes USP) + clamped modifiers.
function stats.effective(base: Block, alloc: Block?, path: Block?, mods: Block?): (Block, number)
	local out, usp = {}, 0
	local cap, mcap = n("stat_path_cap"), n("stat_mod_cap")
	for _, id in data.order do
		local p = (path and path[id]) or 0
		if p > cap then
			usp += p - cap
			p = cap
		end
		local m = math.clamp((mods and mods[id]) or 0, -mcap, mcap)
		out[id] = stats.get(base, id) + ((alloc and alloc[id]) or 0) + p + m
	end
	return out, usp
end

function stats.maxHealth(b: Block): number
	return stats.round(
		n("hp_base")
			+ n("hp_per_vit") * (5 + stats.kOf(b, "VITALITY"))
			+ n("hp_per_con") * (5 + stats.kOf(b, "CON"))
	)
end

-- Keeps the same ratio when the maximum changes.
function stats.rescale(hp: number, oldMax: number, newMax: number): number
	return if oldMax > 0 then hp / oldMax * newMax else newMax
end

function stats.moveMult(b: Block): number
	return math.clamp(1 + 0.01 * stats.kOf(b, "AGILITY"), 0.9, 1.1)
end
function stats.dodgeWindow(b: Block): number
	return math.clamp(0.25 + 0.01 * stats.kOf(b, "REFLEX"), 0.2, 0.35)
end
function stats.fatigueMult(b: Block): number
	return math.clamp(1 - 0.02 * stats.kOf(b, "END"), 0.8, 1.2)
end
function stats.supportMult(b: Block): number
	return math.clamp(1 + 0.02 * stats.kOf(b, "CHA"), 0.9, 1.2)
end

-- Person: K(PERCEPTION) + Observation - 1. Creature: K(PERCEPTION). Unlearned counts as 1.
function stats.perception(b: Block, observation: number?, creature: boolean?): number
	local k = stats.kOf(b, "PERCEPTION")
	return if creature then k else k + math.max(1, observation or 1) - 1
end

function stats.check(b: Block, id: string, prof: number?, difficulty: number): boolean
	return stats.kOf(b, id) + math.max(1, prof or 1) - 1 >= difficulty
end

-- Validates a creation allocation. Returns the unspent points, or nil and a reason.
function stats.allocate(alloc: Block): (number?, string?)
	local left = data.freePoints
	for id, v in alloc do
		if not data.names[id] then
			return nil, "Unknown stat"
		elseif v ~= math.floor(v) or v < 0 then
			return nil, "Invalid points"
		elseif v > data.freeCap then
			return nil, "At most 5 points in one stat"
		end
		left -= v
	end
	if left < 0 then
		return nil, "Only 10 free points"
	end
	return left, nil
end

function stats.spread(name: string): Block?
	local s = data.spreads[name]
	return if s then table.clone(s) else nil
end

-- All 12 stats as rows, for Status and Trusted inspect.
function stats.rows(b: Block): { { id: string, name: string, value: number } }
	local out = {}
	for _, id in data.order do
		table.insert(out, { id = id, name = data.names[id], value = stats.get(b, id) })
	end
	return out
end

return stats
