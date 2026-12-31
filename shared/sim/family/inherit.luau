--!strict
local lineage = require("./lineage")
local aging = require("./aging")
local inherit = {}

-- The estate is a property record keyed by owner. Shares are equal claims
-- on the stored remainder, so indivisible goods and odd tallies stay intact.
local function heirs(p: any, id: string, h: any): { string }
	local children, parents, siblings, dependents = {}, {}, {}, {}
	local row = p.lineages[id]
	for key, r in p.lineages do
		if key == id or r.died then
			continue
		end
		if p.unions[id] == key then
			return { key }
		end
		if lineage.parent(r, id) then
			table.insert(children, key)
		elseif lineage.parent(row, key) then
			table.insert(parents, key)
		elseif lineage.siblings(row, r) then
			table.insert(siblings, key)
		elseif table.find(h.members, key) and r.dependent then
			table.insert(dependents, key)
		end
	end
	for _, group in { children, parents, siblings, dependents } do
		if #group > 0 then
			table.sort(group)
			return group
		end
	end
	return { h.home }
end

function inherit.apply(p: any, id: string, h: any): boolean
	local row = p.lineages[id]
	if not row.died or row.settled then
		return false
	end
	local estate = p.property[id] or {}
	local claims = {}
	for _, key in heirs(p, id, h) do
		local r = p.lineages[key]
		local holder = key
		if r and aging.age(p, key, row.died) < 18 then
			-- The settlement keeps a ward's share if no adult guardian remains.
			holder = h.home
			for _, field in { "guardian", "adopt", "p1", "p2" } do
				local guardian = r[field]
				local g = p.lineages[guardian]
				if g and not g.died and aging.age(p, guardian, row.died) >= 18 then
					holder = guardian
					break
				end
			end
		end
		table.insert(claims, { owner = key, holder = holder })
	end
	local cash = estate.tallies or 0
	estate.paid = math.min(cash, p.debts[id] or 0)
	estate.tallies = cash - estate.paid
	p.debts[id] = nil
	estate.storage = { location = h.storage or h.home, goods = estate.goods }
	estate.goods = nil
	estate.claims = claims
	p.property[id] = estate
	row.settled = true
	return true
end
return inherit
