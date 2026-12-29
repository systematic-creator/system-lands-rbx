--!strict
-- Tag queries (B004, spec 3.21; research 45 section 4.1).
-- A query is { all?, any?, none? } or { oneOf: { query } } with at most one level of oneOf.
-- An invalid query matches nothing and reports an error; it never matches everything.

local tags = require("./tags")

export type Query = {
	all: { string }?,
	any: { string }?,
	none: { string }?,
	oneOf: { Query }?,
	entity: string?,
}

export type Compiled = {
	ok: boolean,
	errors: { string },
	query: Query?,
}

export type Candidate = {
	definitionId: string,
	instanceId: string?,
	tags: tags.TagSet,
}

local tagquery = {}

local ALLOWED_KEYS: { [string]: boolean } =
	{ all = true, any = true, none = true, oneOf = true, entity = true }
local CLAUSES = { "all", "any", "none" }

local function checkClause(
	index: tags.Index,
	clause: any,
	name: string,
	errors: { string },
	seen: { [string]: boolean }?
)
	if clause == nil then
		return
	end
	if type(clause) ~= "table" then
		table.insert(errors, name .. " must be a list of tag IDs")
		return
	end
	local dup: { [string]: boolean } = {}
	for _, term in clause :: { any } do
		if type(term) ~= "string" then
			table.insert(errors, name .. " may only hold tag IDs in the first loop")
			continue
		end
		local row = index.byId[term]
		if row == nil then
			table.insert(errors, "unknown tag in " .. name .. ": " .. term)
		elseif row.availability == "retired" then
			table.insert(errors, "retired tag in " .. name .. ": " .. term)
		elseif row.availability == "reserved" then
			table.insert(errors, "reserved tag in " .. name .. ": " .. term)
		end
		if dup[term] then
			table.insert(errors, "duplicate term in " .. name .. ": " .. term)
		end
		dup[term] = true
		if seen then
			seen[name .. ":" .. term] = true
		end
	end
end

local function validateOne(index: tags.Index, query: any, errors: { string }, allowOneOf: boolean)
	if type(query) ~= "table" then
		table.insert(errors, "query must be a table")
		return
	end
	for key in query :: { [any]: any } do
		if type(key) ~= "string" or not ALLOWED_KEYS[key] then
			table.insert(errors, "unknown query key: " .. tostring(key))
		end
	end
	local terms = 0
	for _, name in CLAUSES do
		local clause = query[name]
		checkClause(index, clause, name, errors, nil)
		if type(clause) == "table" then
			terms += #(clause :: { any })
		end
	end
	local oneOf = query.oneOf
	if oneOf ~= nil then
		if not allowOneOf then
			table.insert(errors, "oneOf cannot nest")
		elseif type(oneOf) ~= "table" or #(oneOf :: { any }) == 0 then
			table.insert(errors, "oneOf must be a non-empty list of queries")
		else
			for _, alt in oneOf :: { any } do
				validateOne(index, alt, errors, false)
				terms += 1
			end
		end
	end
	if terms == 0 then
		table.insert(errors, "empty query is invalid")
	end
	-- A tag required in `all` and excluded in `none` can never match.
	if type(query.all) == "table" and type(query.none) == "table" then
		for _, a in query.all :: { any } do
			for _, n in query.none :: { any } do
				if a == n then
					table.insert(errors, "tag is both required and excluded: " .. tostring(a))
				end
			end
		end
	end
end

function tagquery.compile(index: tags.Index, query: any): Compiled
	local errors: { string } = {}
	validateOne(index, query, errors, true)
	if #errors > 0 then
		return { ok = false, errors = errors, query = nil }
	end
	return { ok = true, errors = errors, query = query :: Query }
end

local function clauseMatches(set: tags.TagSet, query: Query): boolean
	if query.all then
		for _, id in query.all do
			if not set[id] then
				return false
			end
		end
	end
	if query.any and #query.any > 0 then
		local found = false
		for _, id in query.any do
			if set[id] then
				found = true
				break
			end
		end
		if not found then
			return false
		end
	end
	if query.none then
		for _, id in query.none do
			if set[id] then
				return false
			end
		end
	end
	if query.oneOf then
		local anyAlt = false
		for _, alt in query.oneOf do
			if clauseMatches(set, alt) then
				anyAlt = true
				break
			end
		end
		if not anyAlt then
			return false
		end
	end
	return true
end

-- True when the compiled query matches the set. An invalid query never matches.
function tagquery.matches(compiled: Compiled, set: tags.TagSet): boolean
	if not compiled.ok or compiled.query == nil then
		return false
	end
	return clauseMatches(set, compiled.query)
end

local function candidateBefore(a: Candidate, b: Candidate): boolean
	if a.definitionId ~= b.definitionId then
		return a.definitionId < b.definitionId
	end
	return (a.instanceId or "") < (b.instanceId or "")
end

-- Returns matching candidates once each, sorted by definition ID then instance ID (ASCII order).
-- The second return is the error list; it is empty on success.
function tagquery.select(compiled: Compiled, candidates: { Candidate }): ({ Candidate }, { string })
	if not compiled.ok then
		return {}, compiled.errors
	end
	local out: { Candidate } = {}
	local seen: { [string]: boolean } = {}
	for _, c in candidates do
		local key = c.definitionId .. "\0" .. (c.instanceId or "")
		if not seen[key] and tagquery.matches(compiled, c.tags) then
			seen[key] = true
			table.insert(out, c)
		end
	end
	table.sort(out, candidateBefore)
	return out, {}
end

return tagquery
