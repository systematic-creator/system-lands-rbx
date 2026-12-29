--!strict
-- Tag sets, effective tags and one-step inheritance (B004, spec 3.21 and 5.1).
-- Tags are plain sets { [tagId] = true }. This module never loads data: the session passes the registry in.

export type TagSet = { [string]: boolean }

export type RegistryRow = {
	id: string,
	family: string,
	availability: string,
	visibility: string,
	[string]: any,
}

export type RegistryData = {
	schemaVersion: number,
	families: { { id: string, [string]: any } },
	tags: { RegistryRow },
	aliases: { [string]: string },
}

export type Index = {
	byId: { [string]: RegistryRow },
	families: { [string]: boolean },
	aliases: { [string]: string },
	order: { string },
	total: number,
	active: number,
	reserved: number,
}

-- Inputs for resolving one entity's effective tags, in the order spec 3.21 lists.
export type ResolveInput = {
	typeTags: { string }?,
	derivedType: { string }?,
	-- The inheritance source's own authored and derived type tags. Never its inherited tags.
	inheritedFrom: { string }?,
	instance: { string }?,
	derivedInstance: { string }?,
	-- Family defaults, for example { rarity = "rarity.common" }, applied only if that family is empty.
	defaults: { [string]: string }?,
}

local tags = {}

-- `<family>.<name>`: one dot, lowercase ASCII, at most 32 characters, name starts with a letter.
function tags.isValidId(id: string): boolean
	if #id > 32 then
		return false
	end
	return string.match(id, "^[a-z]+%.[a-z][a-z0-9_]*$") ~= nil
		and string.find(id, "__", 1, true) == nil
		and string.sub(id, -1) ~= "_"
end

function tags.buildIndex(registry: RegistryData): Index
	local index: Index = {
		byId = {},
		families = {},
		aliases = {},
		order = {},
		total = 0,
		active = 0,
		reserved = 0,
	}
	for _, family in registry.families do
		index.families[family.id] = true
	end
	for _, row in registry.tags do
		assert(index.byId[row.id] == nil, "duplicate tag id: " .. row.id)
		index.byId[row.id] = row
		table.insert(index.order, row.id)
		index.total += 1
		if row.availability == "active" then
			index.active += 1
		elseif row.availability == "reserved" then
			index.reserved += 1
		end
	end
	for alias, target in registry.aliases do
		index.aliases[alias] = target
	end
	table.sort(index.order)
	return index
end

-- Resolves an alias to its registry ID. Returns the ID itself when it is already a registry ID.
function tags.canonical(index: Index, id: string): string?
	if index.byId[id] ~= nil then
		return id
	end
	local alias = index.aliases[id]
	if alias ~= nil and index.byId[alias] ~= nil then
		return alias
	end
	return nil
end

function tags.familyOf(id: string): string
	return string.match(id, "^([a-z_]+)%.") or ""
end

function tags.fromList(list: { string }?): TagSet
	local set: TagSet = {}
	if list then
		for _, id in list do
			set[id] = true
		end
	end
	return set
end

function tags.toSortedList(set: TagSet): { string }
	local list: { string } = {}
	for id in set do
		table.insert(list, id)
	end
	table.sort(list)
	return list
end

function tags.has(set: TagSet, id: string): boolean
	return set[id] == true
end

function tags.count(set: TagSet): number
	local n = 0
	for _ in set do
		n += 1
	end
	return n
end

function tags.union(a: TagSet, b: TagSet): TagSet
	local out = table.clone(a)
	for id in b do
		out[id] = true
	end
	return out
end

local function addAll(set: TagSet, list: { string }?)
	if list then
		for _, id in list do
			set[id] = true
		end
	end
end

local function familyPresent(set: TagSet, family: string): boolean
	for id in set do
		if tags.familyOf(id) == family then
			return true
		end
	end
	return false
end

-- Resolves effective tags (spec 3.21):
-- type + derived type, then inherited (one step), then instance, then derived instance, then defaults.
function tags.resolve(input: ResolveInput): TagSet
	local set: TagSet = {}
	addAll(set, input.typeTags)
	addAll(set, input.derivedType)
	addAll(set, input.inheritedFrom)
	addAll(set, input.instance)
	addAll(set, input.derivedInstance)
	if input.defaults then
		local families: { string } = {}
		for family in input.defaults do
			table.insert(families, family)
		end
		table.sort(families)
		for _, family in families do
			if not familyPresent(set, family) then
				set[input.defaults[family]] = true
			end
		end
	end
	return set
end

-- The tags a source may pass on: its own type tags and derived type tags only (one step).
function tags.inheritable(sourceType: { string }?, sourceDerived: { string }?): { string }
	local set: TagSet = {}
	addAll(set, sourceType)
	addAll(set, sourceDerived)
	return tags.toSortedList(set)
end

return tags
