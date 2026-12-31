--!strict
-- R45 §4.3. Inputs use resolved TagSets, never client visibility filters.
local tags = require("../core/tags")
local query = require("../core/tagquery")
local index = tags.buildIndex(require("../data/tags"))
local rules = {}

function rules.source(rule, e)
	if not e.success or (rule.action and rule.action ~= e.action) then
		return false
	end
	if not rule.match then
		return rule.action ~= nil
	end
	local compiled = query.compile(index, rule.match)
	for _, field in { "ability", "recipe", "target", "item", "action" } do
		if not rule.subject or rule.subject == field then
			local set = e[field .. "Tags"]
			if set and query.matches(compiled, set) then
				return true
			end
		end
	end
	return false
end

-- Called once per admitted action. Stable keys distinguish independent counters.
function rules.record(state, rule, e)
	if rule.from == "actions" and rules.source(rule, e) then
		state.counters = state.counters or {}
		state.counters[rule.id] = math.min(rule.need or 1, (state.counters[rule.id] or 0) + 1)
	end
	for _, child in rule.all or rule.any or {} do
		rules.record(state, child, e)
	end
end

-- Context collections contain learned/unlocked rows {id,tags,level/tier,completed}.
function rules.met(rule, ctx)
	if rule.all or rule.any then
		for _, child in rule.all or rule.any do
			if rules.met(child, ctx) then
				if rule.any then
					return true
				end
			elseif rule.all then
				return false
			end
		end
		return rule.all ~= nil
	end
	local from = rule.from
	local need = rule.need or 1
	if from == "actions" then
		return ((ctx.counters or {})[rule.id] or 0) >= need
	end
	local compiled = query.compile(index, rule.match)
	if from == "self" or from == "place" then
		return ctx[from] ~= nil and query.matches(compiled, ctx[from])
	end
	if from ~= "paths" and from ~= "skills" and from ~= "proficiencies" then
		return false
	end
	local seen = {}
	for _, row in ctx[from] or {} do
		local meets = if rule.at == "completed"
			then row.completed
			else (row.tier or row.level or 0) >= (rule.at or 0)
		if meets and not seen[row.id] and query.matches(compiled, row.tags) then
			seen[row.id] = true
			need -= 1
			if need == 0 then
				return true
			end
		end
	end
	return false
end
return rules
