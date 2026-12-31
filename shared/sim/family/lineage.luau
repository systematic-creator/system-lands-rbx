--!strict
local aging = require("./aging")
local lineage = {}

function lineage.parent(row: any, id: string): boolean
	return row.p1 == id or row.p2 == id or row.adopt == id
end

function lineage.siblings(a: any, b: any): boolean
	for _, key in { "p1", "p2", "adopt" } do
		if a[key] and lineage.parent(b, a[key]) then
			return true
		end
	end
	return false
end

function lineage.eligible(p: any, a: string, b: string, day: number): boolean
	local x, y = p.lineages[a], p.lineages[b]
	return a ~= b
		and x ~= nil
		and y ~= nil
		and not x.died
		and not y.died
		and aging.age(p, a, day) >= 21
		and aging.age(p, b, day) >= 21
		and not lineage.parent(x, b)
		and not lineage.parent(y, a)
		and not lineage.siblings(x, y)
end

-- Proposal and familiarity checks belong to the caller.
function lineage.partner(p: any, a: string, b: string, day: number, agreeA: boolean, agreeB: boolean): boolean
	if not agreeA or not agreeB or p.unions[a] or p.unions[b] or not lineage.eligible(p, a, b, day) then
		return false
	end
	p.unions[a], p.unions[b] = b, a
	return true
end

function lineage.separate(p: any, id: string)
	local other = p.unions[id]
	if other then
		p.unions[other], p.unions[id] = nil, nil
	end
end
return lineage
