--!strict
-- Per-cell changes against the generated baseline (B028, spec 3.3 and 3.13).
-- Seeded tree age and trait are never stored; only charges, timing and whether the tree is known.

local tune = require("../core/tune")
local tuning = require("../data/tuning")
local nodes = require("../data/nodes")
local placement = require("./placement")

export type NodeDelta = { c: number?, at: number?, known: boolean?, took: boolean? }
export type CellDelta = { nodes: { [string]: NodeDelta }?, removed: { string }?, site: { [string]: any }? }
export type Deltas = { [string]: CellDelta }

local deltas = {}

local DAY = tune.number(tuning, "day_seconds")
local TREE_REGROW = tune.number(tuning, "tree_regrow_days") * DAY
local PER_DAY = tune.number(tuning, "plant_regrow_per_day")

local function cellOf(d: Deltas, key: string): CellDelta
	local c = d[key]
	if not c then
		c = {}
		d[key] = c
	end
	return c
end

local function nodeOf(d: Deltas, key: string, id: string): NodeDelta
	local c = cellOf(d, key)
	local list = c.nodes or {}
	c.nodes = list
	local n = list[id]
	if not n then
		n = {}
		list[id] = n
	end
	return n
end

function deltas.peek(d: Deltas, key: string, id: string): NodeDelta?
	local c = d[key]
	return if c and c.nodes then c.nodes[id] else nil
end

-- Current charges, applying regrowth since the node was last changed.
function deltas.charges(d: Deltas, key: string, o: any, now: number): number
	local max = placement.charges(o.def, o.age)
	local n = deltas.peek(d, key, o.id)
	if not n or n.c == nil then
		return max
	end
	local def = nodes[o.def]
	local since = now - (n.at or now)
	if def.regrow == "tree" then
		return if n.c == 0 and since >= TREE_REGROW then max else n.c
	elseif def.regrow == "plant" then
		return math.min(max, n.c + math.floor(since / DAY * PER_DAY))
	end
	return n.c
end

function deltas.reveal(d: Deltas, key: string, o: any)
	if placement.isTree(o.def) then
		nodeOf(d, key, o.id).known = true
	end
end

function deltas.known(d: Deltas, key: string, id: string): boolean
	local n = deltas.peek(d, key, id)
	return n ~= nil and n.known == true
end

-- Takes up to `amount` charges. Returns charges taken and whether the trait unit is among them.
function deltas.harvest(d: Deltas, key: string, o: any, amount: number, now: number): (number, boolean)
	local have = deltas.charges(d, key, o, now)
	local take = math.min(have, amount)
	if take <= 0 then
		return 0, false
	end
	local n = nodeOf(d, key, o.id)
	if have == placement.charges(o.def, o.age) then
		n.took = nil
	end
	local trait = o.trait ~= nil and not n.took
	if trait then
		n.took = true
	end
	n.c = have - take
	n.at = math.floor(now)
	deltas.reveal(d, key, o)
	return take, trait
end

function deltas.remove(d: Deltas, key: string, id: string)
	local c = cellOf(d, key)
	local list = c.removed or {}
	c.removed = list
	if not table.find(list, id) then
		table.insert(list, id)
	end
end

function deltas.isRemoved(d: Deltas, key: string, id: string): boolean
	local c = d[key]
	return c ~= nil and c.removed ~= nil and table.find(c.removed, id) ~= nil
end

return deltas
