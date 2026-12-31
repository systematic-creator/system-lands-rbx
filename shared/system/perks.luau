--!strict
local rules = require("./tagrules")
local perks = {}

function perks.workSpeed(level)
	return math.clamp(level - 1, 0, 9) * 0.02
end

-- Fractions, grouped by effect kind. Pass only the displayed title's
-- definition. Supply the relevant proficiency level for work speed.
function perks.combine(c, definitions, kind, title, context, level)
	local add = if kind == "workSpeed" and level then perks.workSpeed(level) else 0
	local mult = 1
	local function include(def)
		if def and def.kind == kind and (not def.condition or rules.met(def.condition, context or {})) then
			add += def.add or 0
			mult = math.max(mult, def.mult or 1)
		end
	end
	for _, row in (c.paths and c.paths.granted) or {} do
		if row.perk then
			include(definitions[row.perk])
		end
	end
	include(title)
	return math.min(add, 0.5), math.min(mult, 1.25)
end

return perks
