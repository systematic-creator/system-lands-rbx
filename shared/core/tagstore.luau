--!strict
-- Stored instance tags (B018, spec 3.21 and 5.3): a sorted list of at most 2 IDs, nil when empty.
-- Also caches effective tags per entity until that entity changes.

local tags = require("./tags")

export type Stored = { string }?
export type Cache = { [string]: tags.TagSet }

local tagstore = {}

tagstore.MAX = 2

-- True when the registry allows this tag to be stored on an instance.
function tagstore.storable(index: tags.Index, id: string): boolean
	local row = index.byId[id]
	return row ~= nil and row.availability == "active" and table.find(row.source or {}, "instance") ~= nil
end

-- Returns a normalized copy, or nil plus a reason.
function tagstore.normalize(list: Stored): (Stored, string?)
	if list == nil or #list == 0 then
		return nil, nil
	end
	local set: tags.TagSet = {}
	for _, id in list do
		if set[id] then
			return nil, "duplicate instance tag " .. id
		end
		set[id] = true
	end
	local out = tags.toSortedList(set)
	if #out > tagstore.MAX then
		return nil, "more than 2 instance tags"
	end
	return out, nil
end

function tagstore.validate(index: tags.Index, list: any): (boolean, string?)
	if list == nil then
		return true, nil
	end
	if type(list) ~= "table" or #list == 0 or #list > tagstore.MAX then
		return false, "tg must hold 1 or 2 tags"
	end
	local n = 0
	for _ in list do
		n += 1
	end
	if n ~= #list then
		return false, "tg must be a list"
	end
	for i, id in list do
		if type(id) ~= "string" or not tagstore.storable(index, id) then
			return false, "tag cannot be stored: " .. tostring(id)
		end
		if i > 1 and list[i - 1] >= id then
			return false, "tg must be sorted and unique"
		end
	end
	return true, nil
end

function tagstore.add(index: tags.Index, list: Stored, id: string): (Stored, string?)
	if not tagstore.storable(index, id) then
		return list, "tag cannot be stored: " .. id
	end
	local copy = if list then table.clone(list) else {}
	table.insert(copy, id)
	local out, err = tagstore.normalize(copy)
	if err then
		return list, err
	end
	return out, nil
end

function tagstore.remove(list: Stored, id: string): Stored
	if not list then
		return nil
	end
	local copy = table.clone(list)
	local i = table.find(copy, id)
	if i then
		table.remove(copy, i)
	end
	return (tagstore.normalize(copy))
end

function tagstore.has(list: Stored, id: string): boolean
	return list ~= nil and table.find(list, id) ~= nil
end

function tagstore.equal(a: Stored, b: Stored): boolean
	local na, nb = if a then #a else 0, if b then #b else 0
	if na ~= nb then
		return false
	end
	if a and b then
		for i = 1, na do
			if a[i] ~= b[i] then
				return false
			end
		end
	end
	return true
end

function tagstore.newCache(): Cache
	return {}
end

function tagstore.effective(cache: Cache, key: string, build: () -> tags.ResolveInput): tags.TagSet
	local hit = cache[key]
	if hit then
		return hit
	end
	local set = tags.resolve(build())
	cache[key] = set
	return set
end

function tagstore.invalidate(cache: Cache, key: string)
	cache[key] = nil
end

return tagstore
