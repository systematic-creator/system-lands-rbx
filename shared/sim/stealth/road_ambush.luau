--!strict
-- Road ambush rules: Observation checks, group size and limits (B125, B137, spec 3.15 and 3.22).

local stats = require("../../system/stats")
local encounter = require("../combat/encounter")
local movement = require("../movement")

local road: any = {}
road.EVENT = "event.vw.road_ambush"
road.FOE = "tpl.npc.barkcutter"
-- The 4-tile check is difficulty 2 (D66), so an ordinary character can be caught off guard.
road.CHECKS = { { d = 12, need = 10 }, { d = 8, need = 5 }, { d = 4, need = 2 } }
road.OFFER = 3
road.PRICE = 5
road.WARN, road.WARN_BRACED = 1.5, 2.5
road.SPAWN = 20
road.LEAVE = 32
road.RULES = {
	Calm = { max = 1, cooldown = 2400, calm = true },
	Standard = { max = 2, cooldown = 1200 },
	Eventful = { max = math.huge, cooldown = 900 },
}
-- Sites by cell. axis is the road direction; at is the road tile in the middle of the site.
road.SITES = {
	["3_6"] = { at = { 107, 208 }, axis = { 1, 0 } },
	["9_6"] = { at = { 296, 208 }, axis = { 1, 0 } },
	["15_6"] = { at = { 496, 208 }, axis = { 1, 0 } },
	["16_8"] = { at = { 528, 267 }, axis = { 0, 1 }, after = "use:pt.marn_tree" },
}
road.SIGNS = {
	{
		d = 16,
		name = "Scattered goods",
		text = "Cart goods lie scattered by the road, as if someone fled in a hurry.",
	},
	{
		d = 8,
		name = "Cut branches",
		text = "Freshly cut branches and a split-axe mark. Someone is waiting nearby.",
	},
}

-- Observation check (D62): K(PERCEPTION) + Observation - 1.
function road.score(block: any, observation: number?): number
	return stats.perception(block, observation)
end

-- How many Barkcutters take part. 0 skips the event.
function road.size(setting: string, free: number, people: number): number
	local rule = road.RULES[setting] or road.RULES.Standard
	local list = {}
	for i = 1, math.min(rule.max, free) do
		list[i] = road.FOE
	end
	return #encounter.choose(list, encounter.budget(people))
end

-- Why no ambush may start now, or nil. c = { now, ready, loaded, last, lastMajor, active, threat,
-- events, sheltered, finale, people, wounded, site, busy, cleared, dist }
function road.blocked(c: any): string?
	local site = road.SITES[c.site]
	if not site or c.sheltered then
		return "No ambush site here"
	elseif not c.events then
		return "Events have not begun"
	elseif c.active or c.threat then
		return "Another threat is active"
	elseif c.finale then
		return "Not during the finale"
	elseif c.now < (c.ready or 0) then
		return "Too soon after the last ambush"
	elseif c.now - (c.loaded or 0) < 180 then
		return "Too soon after loading"
	elseif c.lastMajor and c.now - c.lastMajor < 600 then
		return "Too soon after another threat"
	elseif c.last and c.now - c.last < 1200 then
		return "Already happened here today"
	elseif (c.wounded or 0) >= (if c.people == 1 then 1 else 2) then
		return "The party is wounded"
	elseif c.busy then
		return "The site is busy"
	elseif site.after and not c.cleared then
		return "The fallen tree is still there"
	elseif (c.dist or 0) < road.SPAWN then
		return "Too close to the site"
	end
	return nil
end

function road.centre(key: string): (number, number)
	local s = road.SITES[key]
	return s.at[1] + 0.5, s.at[2] + 0.5
end

-- Two signs on each approach, on the road's edge.
function road.signs(key: string): { any }
	local s, out = road.SITES[key], {}
	for _, side in { -1, 1 } do
		for i, g in road.SIGNS do
			table.insert(out, {
				id = "sign" .. side .. "_" .. i,
				kind = "temp",
				name = g.name,
				label = "Examine: " .. g.name,
				text = g.text,
				x = s.at[1] + s.axis[1] * g.d * side + s.axis[2],
				z = s.at[2] + s.axis[2] * g.d * side + s.axis[1],
			})
		end
	end
	return out
end

-- Runs every check the party has reached and not yet made. ev.done counts finished checks.
-- who = { { id, score, sees } }. Returns (index, id?) for the first success, or (last index, nil).
function road.check(ev: any, dist: number, who: { any }): (number?, string?)
	local last = nil
	for i = (ev.done or 0) + 1, #road.CHECKS do
		local c = road.CHECKS[i]
		if dist > c.d then
			break
		end
		ev.done, last = i, i
		for _, m in who do
			if m.sees ~= false and m.score >= c.need then
				return i, m.id
			end
		end
	end
	return last, nil
end

function road.dist(key: string, x: number, z: number): number
	local cx, cz = road.centre(key)
	return movement.distance(cx, cz, x, z)
end

local ARROWS = { "E >", "SE", "S v", "SW", "< W", "NW", "N ^", "NE" }
local NAMES = { "east", "southeast", "south", "southwest", "west", "northwest", "north", "northeast" }
function road.bearing(dx: number, dz: number): (string, string)
	local i = math.floor(math.atan2(dz, dx) / (math.pi / 4) + 0.5) % 8 + 1
	return ARROWS[i], NAMES[i]
end

return road
