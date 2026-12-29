--!strict
-- What a player may see of an entry's tags, and the chip rules for filters (spec 3.18, 3.21).

local tagview = {}
tagview.MAX_CHIPS = 8
tagview.COMPACT = 3
tagview.UNKNOWN_HINT = "There is more to learn about this."

function tagview.family(id: string): string
	return string.match(id, "^([^.]+)") or id
end

function tagview.label(id: string): string
	local s = string.gsub(string.match(id, "%.(.+)$") or id, "_", " ")
	return string.upper(string.sub(s, 1, 1)) .. string.sub(s, 2)
end

-- Splits tags into the visible list and whether a learnable tag is still hidden.
-- `known` lists discoverable tags the player has learned; `all` reveals every discoverable tag.
function tagview.visible(
	index: any,
	list: { string },
	known: { [string]: boolean }?,
	all: boolean?
): ({ string }, boolean)
	local out, hidden, seen = {}, false, {}
	for _, id in list do
		local row = index.byId[id]
		if row and not seen[id] and row.visibility ~= "internal" then
			seen[id] = true
			if row.visibility == "public" or all or (known and known[id]) then
				table.insert(out, id)
			else
				hidden = true
			end
		end
	end
	return out, hidden
end

function tagview.compact(list: { string }): { string }
	local out = {}
	for _, id in list do
		if id ~= "rarity.common" and #out < tagview.COMPACT then
			table.insert(out, id)
		end
	end
	return out
end

-- Up to 8 chips from the given families, most common first, then by ID.
function tagview.chips(entries: { any }, families: { string }): { string }
	local allowed: { [string]: boolean } = {}
	for _, f in families do
		allowed[f] = true
	end
	local counts: { [string]: number } = {}
	local ids = {}
	for _, e in entries do
		for _, id in e.tags or {} do
			if allowed[tagview.family(id)] then
				if not counts[id] then
					table.insert(ids, id)
				end
				counts[id] = (counts[id] or 0) + 1
			end
		end
	end
	table.sort(ids, function(a, b)
		if counts[a] ~= counts[b] then
			return counts[a] > counts[b]
		end
		return a < b
	end)
	while #ids > tagview.MAX_CHIPS do
		table.remove(ids)
	end
	return ids
end

-- Chips in one family widen the list; chips across families narrow it.
function tagview.matches(list: { string }?, selected: { [string]: boolean }): boolean
	local need: { [string]: boolean } = {}
	for id, on in selected do
		if on then
			need[tagview.family(id)] = false
		end
	end
	for _, id in list or {} :: { string } do
		if selected[id] then
			need[tagview.family(id)] = true
		end
	end
	for _, ok in need do
		if not ok then
			return false
		end
	end
	return true
end

function tagview.filter(entries: { any }, selected: { [string]: boolean }): { any }
	local out = {}
	for _, e in entries do
		if tagview.matches(e.tags, selected) then
			table.insert(out, e)
		end
	end
	return out
end

function tagview.shared(a: { string }, b: { string }): { string }
	local out = {}
	for _, id in a do
		if table.find(b, id) then
			table.insert(out, id)
		end
	end
	return out
end

return tagview
