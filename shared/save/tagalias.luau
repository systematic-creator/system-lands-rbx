--!strict
-- Maps retired instance tag IDs in a save to their replacements before validation (B018, R45 section 5).

local tags = require("../core/tags")

local tagalias = {}

local function fix(index: tags.Index, rec: any): number
	if type(rec) ~= "table" or type(rec.tg) ~= "table" then
		return 0
	end
	local changed = 0
	local set: { [string]: boolean } = {}
	for _, id in rec.tg do
		if type(id) ~= "string" then
			return 0 -- left for the validator to reject
		end
		local row = index.byId[id]
		local target = id
		if row and row.replaced_by then
			target = row.replaced_by
		elseif not row and index.aliases[id] then
			target = index.aliases[id]
		end
		if target ~= id then
			changed += 1
		end
		set[target] = true
	end
	if changed > 0 then
		rec.tg = tags.toSortedList(set)
	end
	return changed
end

local function each(t: any): { [any]: any }
	return if type(t) == "table" then t else {}
end

-- Rewrites in place and returns how many IDs changed.
function tagalias.apply(payload: any, index: tags.Index): number
	local n = 0
	if type(payload) ~= "table" then
		return 0
	end
	for _, c in each(payload.characters) do
		n += fix(index, c)
	end
	for _, c in each(payload.creatures) do
		n += fix(index, c)
	end
	for _, inv in each(payload.inventories) do
		if type(inv) == "table" then
			for _, s in each(inv.items) do
				n += fix(index, s)
			end
		end
	end
	for _, region in each(payload.regions) do
		if type(region) == "table" then
			for _, cell in each(region.cells) do
				n += fix(index, cell)
			end
		end
	end
	return n
end

return tagalias
