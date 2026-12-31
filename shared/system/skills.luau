--!strict
-- Character.skills is keyed by skill ID. Reward grants may contain only level.
local skills = {}
skills.cost = { Minor = 1, Lesser = 1, Greater = 2 }
skills.cap = { Minor = 10, Lesser = 15, Greater = 20 }

function skills.used(c, defs)
	local used = 0
	for id, row in c.skills or {} do
		if row.equipped then
			used += skills.cost[defs[id].grade]
		end
	end
	return used
end

function skills.equip(c, defs, id, enabled, inCombat)
	local row = c.skills and c.skills[id]
	if inCombat or not row or not defs[id] then
		return false
	end
	if enabled and not row.equipped and skills.used(c, defs) + skills.cost[defs[id].grade] > 4 then
		return false
	end
	row.equipped = enabled
	return true
end

function skills.grant(c, defs, id, inCombat)
	local def = defs[id]
	if not def or not skills.cost[def.grade] or not string.match(id, "^skill%.") then
		return false
	end
	c.skills = c.skills or {}
	if c.skills[id] then
		return false
	end
	c.skills[id] = { level = 1, practice = 0 }
	skills.equip(c, defs, id, true, inCombat)
	return true
end

-- proof is a resolved qualifying feat (Challenging+ defeat or Journeyman work).
function skills.use(c, defs, id, success, facets, proof)
	local row = c.skills and c.skills[id]
	if not success or not row or not row.equipped then
		return false
	end
	if proof then
		row.proof = true
	end
	for facet, active in facets or {} do
		if active then
			row.facets = row.facets or {}
			row.facets[facet] = (row.facets[facet] or 0) + 1
		end
	end
	if row.level < skills.cap[defs[id].grade] then
		row.practice = (row.practice or 0) + 1
		if row.practice >= 5 * row.level then
			row.level += 1
			row.practice = 0
		end
	end
	return true
end

function skills.scale(level, field, value)
	if value and (field == "damage" or field == "healing" or field == "absorption") then
		return value * (1 + 0.02 * (level - 1))
	end
	return value
end

return skills
