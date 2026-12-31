--!strict
-- Basic Paths. Definitions and resolved event tags stay outside the save.
local slots = require("./slots")
local prof = require("./proficiencies")
local rules = require("./tagrules")
local paths = {}
local basic = { 10, 30, 60, 100, 150 }
local class = { 20, 40, 60, 80, 100 }
local gates = {
	["path.bushcraft.basic"] = { "prof.bushcraft", 4 },
	["path.builder.basic"] = { "prof.construction", 4 },
	["path.fieldkeeper.basic"] = { "prof.bushcraft", 3 },
	["path.herbal.basic"] = { "prof.herbalism", 3 },
	["path.angler.basic"] = { "prof.fishing", 3 },
	["path.crafter.basic"] = { "prof.carpentry", 3 },
}
local quiet = "path.quiet_step.basic"

function paths.unlock(c, id, kind)
	c.paths = c.paths or {}
	local s = c.paths
	s.active = s.active or {}
	s.locks = s.locks or {}
	s.rows = s.rows or {}
	if s.rows[id] then
		return false
	end
	s.rows[id] = { kind = kind, tier = 0, steps = 0, floor = 0 }
	return true
end

-- Return newly reached tiers for the reward layer. A zero delta rechecks gates.
local function advance(c, id, amount, reached)
	local row = c.paths.rows[id]
	local thresholds = if row.kind == "Class" then class else basic
	row.steps += amount
	while not row.completed and row.steps >= thresholds[row.tier + 1] do
		local tier = row.tier + 1
		local gate = gates[id]
		if (id == quiet and tier == 3) or (tier == 4 and gate and prof.level(c, gate[1]) < gate[2]) then
			row.steps = thresholds[tier]
			return
		end
		row.tier = tier
		row.floor = thresholds[tier]
		table.insert(reached, { id = id, tier = tier })
		slots.reached(c.paths, row)
	end
	if row.completed then
		row.steps = row.floor
	end
end

function paths.insight(c, amount)
	local reached = {}
	local id = c.paths and c.paths.active and c.paths.active.class
	if not id or amount <= 0 then
		return reached, amount
	end
	local applied = math.min(amount, 100 - c.paths.rows[id].steps)
	advance(c, id, applied, reached)
	return reached, amount - applied
end

local function steps(id, e, weight, paid, sources)
	if id == quiet then
		return if paid then 1 else 0
	end
	if id == "path.trailwise.basic" and e.action == "unseen_passage" then
		return if e.firstPassage then 1 else 0
	end
	if id == "path.lone_hunt.basic" then
		if not e.solo then
			return 0
		end
		if e.action == "ambush_opener" or e.action == "knockout" then
			return 1
		end
	end
	if id == "path.shieldmates.basic" and (e.action == "knockout" or e.action == "distraction") then
		return if e.assistsAmbush then 1 else 0
	end
	for _, source in sources or {} do
		if rules.source(source, e) then
			return weight
		end
	end
	return 0
end

-- defs[id] = {sources={...}, prerequisite=...}. The caller evaluates unlock
-- offers with rules.met after recording, so this event cannot pay a new Path.
function paths.event(c, e, defs, memory)
	local reached = {}
	local weight, paid = prof.event(c, e, memory)
	if weight == 0 then
		return reached
	end
	local s = c.paths
	for _, def in defs do
		if def.prerequisite then
			rules.record(s, def.prerequisite, e)
		end
	end
	for _, key in slots.available(s) do
		local id = s.active and s.active[key]
		if id and key ~= "class" then
			advance(c, id, steps(id, e, weight, paid, defs[id] and defs[id].sources), reached)
		end
	end
	return reached
end
return paths
