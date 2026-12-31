--!strict
local tags = require("../core/tags")
local skills = require("./skills")
local evolve = {}
local aimed = "skill.aimed_shot"
local eye = "skill.foragers_eye"
local quarry = "skill.keen_quarry"
local covering = "skill.covering_shot"
local bow = {
	distant = "skill.longshot",
	moving = "skill.snap_shot",
	protecting = covering,
}
local deep = {
	["skill.hunters_mark"] = "skill.hunters_mark_deep",
	["skill.brace"] = "skill.brace_deep",
}
local nextGrade = { Minor = "Lesser", Lesser = "Greater" }

-- Count one resolved joint use in the same outing, in either order.
function evolve.together(c)
	local rows = c.skills or {}
	if rows[aimed] and rows[aimed].equipped and rows[eye] and rows[eye].equipped then
		rows[aimed].together = math.min(10, (rows[aimed].together or 0) + 1)
	end
end

-- Explicit output tags replace inheritance for the two exceptions in 4.8.
function evolve.skillTags(defs, id)
	local source = nil
	for base, output in deep do
		if id == output then
			source = base
		end
	end
	if id == bow.distant or id == bow.moving then
		source = aimed
	end
	return tags.toSortedList(tags.resolve({
		typeTags = defs[id].tags,
		inheritedFrom = if source then defs[source].tags else nil,
	}))
end

local function result(defs, id)
	return { id = id, grade = defs[id].grade, tags = evolve.skillTags(defs, id) }
end

function evolve.mergePreview(c, defs)
	local rows = c.skills or {}
	local a, b = rows[aimed], rows[eye]
	if
		a
		and b
		and a.level >= 5
		and b.level >= 5
		and (a.together or 0) >= 10
		and defs[quarry]
		and defs[quarry].grade == "Lesser"
		and not rows[quarry]
	then
		return result(defs, quarry)
	end
	return nil
end

-- Class deepening is a caller-authorized high-tier reward, separate from practice.
function evolve.options(c, defs, source, classReward)
	local row = c.skills and c.skills[source]
	local out = {}
	if not row or not defs[source] then
		return out
	end
	if deep[source] then
		local id = deep[source]
		if classReward and defs[id] and skills.cost[defs[id].grade] and not c.skills[id] then
			table.insert(out, result(defs, id))
		end
		return out
	end
	local grade = defs[source].grade
	if not row.proof or row.level < skills.cap[grade] or not nextGrade[grade] then
		return out
	end
	-- Rank the defined forms by usage. Aimed has no separate named form.
	local scores = {}
	for facet, id in bow do
		if source == aimed and defs[id] and defs[id].grade == nextGrade[grade] and not c.skills[id] then
			scores[id] = (row.facets and row.facets[facet]) or 0
			table.insert(out, result(defs, id))
		end
	end
	table.sort(out, function(a, b)
		if scores[a.id] == scores[b.id] then
			return a.id < b.id
		end
		return scores[a.id] > scores[b.id]
	end)
	if #out == 3 and scores[out[3].id] == 0 then
		table.remove(out)
	end
	return out
end

-- Recheck eligibility at confirmation. Preserve inactive status and let grants
-- handle a replacement that no longer fits.
function evolve.confirm(c, defs, source, id, inCombat, classReward)
	if inCombat then
		return false
	end
	local merge = id == quarry
	if merge then
		if source ~= aimed or not evolve.mergePreview(c, defs) then
			return false
		end
	else
		local eligible = false
		for _, option in evolve.options(c, defs, source, classReward) do
			if option.id == id then
				eligible = true
			end
		end
		if not eligible then
			return false
		end
	end
	local equipped = c.skills[source].equipped
	if merge then
		equipped = equipped or c.skills[eye].equipped
		c.skills[eye] = nil
	end
	c.skills[source] = nil
	-- Merges and class deepening also start at level 1 (new).
	skills.grant(c, defs, id, false)
	if not equipped then
		skills.equip(c, defs, id, false, false)
	end
	return true
end
return evolve
