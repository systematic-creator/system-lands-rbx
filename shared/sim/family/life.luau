--!strict
local rng = require("../../core/rng")
local aging = require("./aging")
local lineage = require("./lineage")
local inherit = require("./inherit")
local life = {}

-- Call on each fortnight boundary. Population includes unmaterialized residents.
-- The caller counts each returned birth before checking the next household.
function life.birth(
	p: any,
	house: string,
	day: number,
	population: number,
	cap: number,
	agreeA: boolean?,
	agreeB: boolean?
): any
	local h = p.households[house]
	local offer = h.offer
	if day <= 0 or day % 14 ~= 0 or day < (h.checked or 0) then
		return nil
	end
	if day == h.checked and (not offer or agreeA == nil or agreeB == nil) then
		return nil
	end
	h.offer = nil
	if day == h.checked and not (agreeA and agreeB) then
		return nil
	end
	h.checked = day
	if population >= math.min(cap, 80) or #h.members >= 6 or (h.food or 0) <= 0 then
		return nil
	end
	local stream = rng.newStream(p.header.seed, "birth.v1." .. house .. "." .. day)
	if rng.nextFloat(stream) >= 0.1 then
		return nil
	end
	for _, a in h.members do
		local b = p.unions[a]
		if not b or not table.find(h.members, b) or not lineage.eligible(p, a, b, day) then
			continue
		end
		if offer and offer.day == day and (offer.a ~= a or offer.b ~= b) then
			continue
		end
		if aging.age(p, a, day) > 44 or aging.age(p, b, day) > 44 then
			continue
		end
		if table.find(h.members, p.player.controlled_id) and not (agreeA and agreeB) then
			if agreeA == false or agreeB == false then
				return nil
			end
			h.offer = { day = day, a = a, b = b }
			return { kind = "offer", house = house, day = day }
		end
		local id = "npc.birth." .. house .. "." .. day
		if p.lineages[id] then
			return nil
		end
		p.lineages[id] = { age0 = 0, day0 = day, p1 = a, p2 = b, guardian = a }
		table.insert(h.members, id)
		return { kind = "birth", person = id, day = day }
	end
	return nil
end

function life.adopt(p: any, house: string, parent: string, child: string, day: number): boolean
	local h = p.households[house]
	local r, c = p.lineages[parent], p.lineages[child]
	if
		not r
		or r.died
		or p.unions[parent]
		or not table.find(h.members, parent)
		or aging.age(p, parent, day) < 21
		or not c
		or c.died
		or not c.council
		or c.adopt
		or aging.age(p, child, day) >= 18
		or #h.members >= 6
		or table.find(h.members, child)
		or (r.adopted and day - r.adopted < 28)
	then
		return false
	end
	for _, id in h.members do
		if id ~= parent and aging.age(p, id, day) >= 18 then
			return false
		end
	end
	r.adopted = day
	c.council, c.adopt, c.guardian = nil, parent, parent
	table.insert(h.members, child)
	return true
end

function life.passing(p: any, house: string, id: string, day: number): any
	local h, row = p.households[house], p.lineages[id]
	local index = table.find(h.members, id)
	if
		not index
		or row.died
		or id == p.player.controlled_id
		or aging.age(p, id, day) < aging.passingAge(p.header.seed, id)
	then
		return nil
	end
	if row.authoredRole then
		local sub = p.lineages[row.understudy]
		if not sub or sub.died or row.understudy == id or aging.age(p, row.understudy, day) < 18 then
			return nil
		end
	end
	row.died = day
	inherit.apply(p, id, h)
	lineage.separate(p, id)
	table.remove(h.members, index)
	return { kind = "notice", event = "passing", person = id, day = day }
end
return life
