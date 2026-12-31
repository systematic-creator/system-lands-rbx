--!strict
-- First-loop growth on one character. Events describe resolved successes, not input.
local defs = require("../data/proficiencies")
local stats = require("./stats")
local prof = {}

function prof.level(c, id)
	local row = c.prof and c.prof[id]
	return if row then row.level else 1
end

function prof.rank(level)
	if level >= 9 then
		return "Expert"
	elseif level >= 6 then
		return "Journeyman"
	elseif level >= 3 then
		return "Apprentice"
	end
	return "Novice"
end

function prof.raceLevel(c)
	local gained = 0
	for id, row in c.prof or {} do
		if defs[id] then
			gained += row.level - 1
		end
	end
	return 1 + math.floor(gained / 10)
end

local function learn(c, id)
	c.prof = c.prof or {}
	c.prof[id] = c.prof[id] or { level = 1, practice = 0 }
	return c.prof[id]
end

function prof.grantLeadership(c)
	if c.prof and c.prof["prof.leadership"] then
		return false
	end
	learn(c, "prof.leadership")
	return true
end

local function statPart(c)
	return 0.7 * stats.kOf(c.stats or {}, "AGILITY") + 0.3 * stats.kOf(c.stats or {}, "DEX")
end
function prof.concealment(c)
	return statPart(c) + prof.level(c, "prof.stealth") - 1
end
function prof.sneakNoise(c, softTread)
	return math.max(
		0.75,
		1.5
			- 0.05 * (prof.level(c, "prof.stealth") - 1)
			- 0.025 * statPart(c)
			- (if softTread then 0.25 else 0)
	)
end

-- unseen_exit requires an unaware hostile and no Suspicious transition.
-- unseen_passage ends in safety; road_unseen requires the whole party unseen at resolution.
local stealth =
	{ unseen_exit = true, unseen_passage = true, ambush_opener = true, knockout = true, road_unseen = true }
local weights = { Trivial = 0, Routine = 1, Challenging = 2, Dangerous = 3 }
local function weight(e)
	if e.dummy or e.finishedSite or e.difficulty == "Trivial" then
		return 0
	end
	if
		e.enemyBudget == 2
		or e.checkDifficulty == 5
		or e.cargoRecovery == "bargain"
		or e.cargoRecovery == "fight"
	then
		return 2
	end
	return weights[e.difficulty or "Routine"] or 0
end

-- Rolling window of paid events only. now is elapsed play time in seconds.
local function admit(state, e)
	local count = 0
	local recent = {}
	for _, r in state.recent or {} do
		if e.now - r.time < 60 then
			table.insert(recent, r)
			if r.action == e.action and r.target == e.target then
				count += 1
			end
		end
	end
	if count >= 3 then
		return false
	end
	table.insert(recent, { time = e.now, action = e.action, target = e.target })
	state.recent = recent
	return true
end

-- One admission shared by practice, prerequisites and all equipped Paths.
-- seq increases per performer across saves. Pass the world's stealth block for
-- stealth events, with performer, encounter and group IDs on the event.
function prof.event(c, e, memory)
	if not e.success or weight(e) == 0 then
		return 0, false
	end
	c.paths = c.paths or {}
	local state = c.paths
	if state.seq and e.seq <= state.seq then
		return 0, false
	end
	state.seq = e.seq
	local quiet = stealth[e.action] == true
	local key
	if quiet then
		key = table.concat({ e.performer, e.encounter, e.group, e.action }, "|")
		if table.find(memory.paid or {}, key) then
			return 0, false
		end
	end
	local id = e.prof
	if quiet then
		id = "prof.stealth"
	elseif e.action == "road_spotted" then
		id = "prof.observation"
	elseif
		id == "prof.stealth"
		or e.action == "toggle_sneak"
		or e.action == "carry"
		or e.action == "set_down"
	then
		id = nil
	end
	if id == "prof.loot" and state.opened and state.opened[e.target] then
		return 0, false
	end
	if not admit(state, e) then
		return 0, false
	end
	if quiet then
		memory.paid = memory.paid or {}
		table.insert(memory.paid, key)
		if #memory.paid > 32 then
			table.remove(memory.paid, 1)
		end
	end
	if id == "prof.loot" then
		state.opened = state.opened or {}
		state.opened[e.target] = true
	end
	if defs[id] and id ~= "prof.leadership" then
		local row = learn(c, id)
		if row.level < 10 then
			row.practice += 1
			if row.practice >= 15 * row.level then
				row.level += 1
				row.practice = 0
			end
		end
	end
	return weight(e), quiet
end
return prof
