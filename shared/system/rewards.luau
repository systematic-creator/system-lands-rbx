--!strict
local stats = require("./stats")
local rewards = {}

-- Each grant ID identifies one reward within a Path tier. Keep the outcome
-- independently of equipped Paths and of later changes to definitions.
local function apply(c, id, def)
	local granted = c.paths.granted
	local outcome = { perk = def.perk, skill = def.skill, slots = def.slots }
	if def.stat then
		local stat = def.stat
		if not table.find(stats.ORDER, stat) then
			return false
		end
		local points = def.points or 1
		local total = points
		for _, row in granted do
			if row.stat == stat then
				total += row.points
			end
		end
		local _, overflow = stats.effective({}, nil, { [stat] = total })
		outcome.stat = stat
		outcome.points = points - overflow
		c.stats = c.stats or {}
		c.stats[stat] = stats.get(c.stats, stat) + outcome.points
		c.usp = (c.usp or 0) + overflow
	end
	if def.usp then
		c.usp = (c.usp or 0) + def.usp
	end
	if def.skill then
		c.skills = c.skills or {}
		c.skills[def.skill] = c.skills[def.skill] or { level = 1 }
	end
	granted[id] = outcome
	return true
end

-- Choices and Seeds carry ordered option IDs. Save only the offered IDs.
function rewards.grant(c, id, def)
	c.paths = c.paths or {}
	local s = c.paths
	s.granted = s.granted or {}
	if s.granted[id] or (s.pending and s.pending[id]) or (s.banked and s.banked[id]) then
		return false
	end
	if def.kind == "Choice" or def.kind == "Seed" then
		if not def.options or #def.options == 0 then
			return false
		end
		local key = if def.kind == "Seed" then "banked" else "pending"
		s[key] = s[key] or {}
		local options = {}
		for i = 1, math.min(3, #def.options) do
			options[i] = def.options[i]
		end
		s[key][id] = options
		return true
	end
	return apply(c, id, def)
end

function rewards.claim(c, id, option, definitions)
	local s = c.paths
	if not s or not s.granted or s.granted[id] then
		return false
	end
	local queue = if s.pending and s.pending[id] then s.pending else s.banked
	if not queue or not queue[id] or not table.find(queue[id], option) or not definitions[option] then
		return false
	end
	if not apply(c, id, definitions[option]) then
		return false
	end
	queue[id] = nil
	return true
end

-- Consume the reached list from paths.event or paths.insight.
function rewards.reached(c, reached, definitions)
	for _, row in reached do
		local tiers = definitions[row.id]
		for _, def in (tiers and tiers[row.tier]) or {} do
			rewards.grant(c, def.id, def)
		end
	end
end

return rewards
