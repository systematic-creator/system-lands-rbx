--!strict
local rng = require("../../core/rng")
local names = require("../../data/names")
local lineage = require("../family/lineage")
local generate = {}
local personalities = { "Warm", "Dry", "Blunt", "Cautious", "Proud", "Cheerful" }
local traits =
	{ "Steady", "Curious", "Frugal", "Protective", "Grudge-holder", "Hearth-minded", "Restless", "Secretive" }
local jobs = { "villager", "farmer", "builder", "herbalist", "collector", "trader" }
local paths = {
	villager = "bushcraft",
	farmer = "fieldkeeper",
	builder = "builder",
	herbalist = "herbal",
	collector = "trailwise",
	trader = "trader",
}

local function stream(seed: number, id: string, purpose: string)
	return rng.newStream(seed, "npc.v1." .. purpose .. "." .. id)
end

local function draw(pool: { string }, s: rng.Stream): string
	return assert(table.remove(pool, rng.nextInt(s, 1, #pool)))
end

-- Regenerate social details by stable ID, including later arrivals.
function generate.person(seed: number, id: string, surname: string): any
	local pool = table.clone(traits)
	local s = stream(seed, id, "traits")
	local job = jobs[rng.nextInt(stream(seed, id, "job"), 1, #jobs)]
	return {
		id = id,
		surname = surname,
		personality = personalities[rng.nextInt(stream(seed, id, "tone"), 1, #personalities)],
		traits = { draw(pool, s), draw(pool, s) },
		jobId = "job." .. job,
		background = "path." .. paths[job] .. ".basic",
	}
end

function generate.household(p: any, house: string): any
	local seed = p.header.seed
	local h = p.households[house]
	if not h then
		local size = rng.nextInt(stream(seed, house, "size"), 1, 6)
		h = {
			members = {},
			home = if rng.nextFloat(stream(seed, house, "home")) < 0.4
				then "loc.vw.asterisk"
				else "loc.vw.mossel_rest",
		}
		p.households[house] = h
		for i = 1, size do
			local id = "npc." .. house .. "." .. i
			local s = stream(seed, id, "age")
			-- (new) Half of slots after the first two are children, about one in four overall.
			local child = i > 2 and rng.nextFloat(s) < 0.5
			local row: any =
				{ age0 = if child then rng.nextInt(s, 2, 15) else rng.nextInt(s, 20, 50), day0 = 0 }
			if child then
				row.dependent = true
				for _, parent in h.members do
					if p.lineages[parent].age0 >= row.age0 + 21 then
						if not row.p1 then
							row.p1, row.guardian = parent, parent
						else
							row.p2 = parent
							break
						end
					end
				end
			end
			p.lineages[id] = row
			table.insert(h.members, id)
			if i == 2 then
				lineage.partner(p, h.members[1], id, 0, true, true)
			end
		end
	end
	local surname = names.family[rng.nextInt(stream(seed, house, "surname"), 1, #names.family)]
	local people = {}
	local pool = table.clone(names.given)
	-- Assign once so a passing never renames the remaining members.
	for _, id in h.members do
		local given = p.lineages[id].given
		if given then
			local index = table.find(pool, given)
			if index then
				table.remove(pool, index)
			end
		end
	end
	for _, id in h.members do
		local row = p.lineages[id]
		if not row.given then
			local s = stream(seed, id, "name")
			repeat
				row.given = draw(pool, s)
			until not names.reserved[row.given .. " " .. surname]
		end
		local person = generate.person(seed, id, surname)
		person.name = row.given .. " " .. surname
		person.household, person.home = house, h.home
		people[id] = person
	end
	return people
end
return generate
