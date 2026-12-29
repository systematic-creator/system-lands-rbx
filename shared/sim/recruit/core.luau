--!strict
-- Recruitment rules (B075, spec 3.9 and 4.3).

local core: any = {}
core.HIRE = 20

local function strongest(list: { number }?): number
	local l = table.clone(list or {})
	table.sort(l, function(a, b)
		return math.abs(a) > math.abs(b)
	end)
	return (l[1] or 0) + (l[2] or 0)
end

function core.score(anchors: { number }?, motives: { number }?, modifier: number?): number
	return strongest(anchors) + strongest(motives) + math.clamp(modifier or 0, -1, 1)
end

function core.band(score: number): string
	return if score <= -1 then "Unwilling" elseif score >= 2 then "Eager" else "Open"
end

-- ctx = { facts, day, kCha, betrayed?, hostile? }
-- Returns the routes open now: a list of "invite", "hire", "persuade", "debt", "expedition".
function core.routes(def: any, ctx: any): { string }
	local r = def.recruit
	if not r or (def.age or 30) < 18 or r.route == "duty" or ctx.betrayed or ctx.hostile then
		return {}
	end
	local done = r.after ~= nil and ctx.facts["done:" .. r.after] == true
	if r.route == "quest" then
		return if done then { "invite" } else {}
	elseif r.route == "hire" then
		return if done then { "hire", "persuade" } else {}
	elseif r.route == "persuade" then
		return if done then { "invite" } else { "persuade" }
	elseif r.route == "debt" then
		return if ctx.facts["debt:" .. def.id] then { "invite" } else { "debt" }
	elseif r.route == "expedition" then
		return if r.after == nil or done then { "expedition" } else {}
	elseif r.route == "score" then
		if r.dutyDays and ctx.day < r.dutyDays then
			return {}
		end
		local band = core.band(core.score(r.anchors, r.motives, r.modifier))
		return if band == "Unwilling" then {} else { "invite" }
	end
	return {}
end

-- Persuasion prompts. The first answer is the right one.
core.prompts = {
	retreat = {
		text = "Before I follow anyone: what do you do when a fight can't be won?",
		right = "We fall back together. Nobody is spent on a lost fight.",
		wrong = "We hold our ground, whatever it costs.",
	},
	wander = {
		text = "Why should I leave my work here to go with you?",
		right = "You'll see far more of Valewood than this outpost.",
		wrong = "I need someone to carry timber.",
	},
}

-- The learned answer always works. Otherwise K(CHA) >= 5 (Hard).
function core.persuade(right: boolean, known: boolean, kCha: number): boolean
	return right and (known or kCha >= 5)
end

return core
