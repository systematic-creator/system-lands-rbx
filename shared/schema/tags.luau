--!strict
-- Tag registry validator (B005, spec 3.21 and 5.1; research 45 section 6).
-- Checks the registry itself. Content-table checks (tags on definitions) arrive with content in later milestones.

local tags = require("../core/tags")

export type Report = {
	ok: boolean,
	errors: { string },
	warnings: { string },
	total: number,
	active: number,
	reserved: number,
	families: number,
}

local schema = {}

local VISIBILITY: { [string]: boolean } = { public = true, discoverable = true, internal = true }
local AVAILABILITY: { [string]: boolean } = { active = true, reserved = true, retired = true }
local SOURCES: { [string]: boolean } = { type = true, derived = true, inherited = true, instance = true }
local TIERS: { [string]: boolean } = { base = true, advanced = true, rare = true }

local function nonEmptyString(v: any): boolean
	return type(v) == "string" and #v > 0
end

function schema.validateRegistry(registry: any): Report
	local errors: { string } = {}
	local warnings: { string } = {}
	local report: Report = {
		ok = false,
		errors = errors,
		warnings = warnings,
		total = 0,
		active = 0,
		reserved = 0,
		families = 0,
	}
	if type(registry) ~= "table" then
		table.insert(errors, "registry must be a table")
		return report
	end
	if type(registry.schemaVersion) ~= "number" then
		table.insert(errors, "registry is missing schemaVersion")
	end

	local families: { [string]: any } = {}
	if type(registry.families) ~= "table" then
		table.insert(errors, "registry is missing the family table")
	else
		for _, family in registry.families do
			if type(family) ~= "table" or not nonEmptyString(family.id) then
				table.insert(errors, "family row without an id")
				continue
			end
			if families[family.id] then
				table.insert(errors, "duplicate family: " .. family.id)
			end
			families[family.id] = family
			report.families += 1
			if not VISIBILITY[family.visibility] then
				table.insert(errors, "family " .. family.id .. " has missing or invalid visibility")
			end
			if not nonEmptyString(family.carriers) then
				table.insert(errors, "family " .. family.id .. " has no carriers")
			end
		end
	end

	local byId: { [string]: any } = {}
	if type(registry.tags) ~= "table" then
		table.insert(errors, "registry is missing tags")
		return report
	end
	for _, row in registry.tags do
		if type(row) ~= "table" or not nonEmptyString(row.id) then
			table.insert(errors, "tag row without an id")
			continue
		end
		local id: string = row.id
		report.total += 1
		if byId[id] then
			table.insert(errors, "duplicate tag id: " .. id)
		end
		byId[id] = row
		if not tags.isValidId(id) then
			table.insert(errors, "malformed tag id: " .. id)
		end
		local prefix = tags.familyOf(id)
		if row.family ~= prefix then
			table.insert(errors, id .. " has family " .. tostring(row.family) .. " but prefix " .. prefix)
		end
		if not families[prefix] then
			table.insert(errors, id .. " uses an undeclared family")
		end
		if prefix == "persona" then
			table.insert(errors, id .. " uses the reserved persona prefix")
		end
		if not VISIBILITY[row.visibility] then
			table.insert(errors, id .. " has missing or invalid visibility")
		elseif row.visibility == "discoverable" and not nonEmptyString(row.reveal) then
			table.insert(errors, id .. " is discoverable but has no reveal rule")
		end
		if row.visibility ~= "internal" then
			if not nonEmptyString(row.description_key) then
				table.insert(errors, id .. " has no description key")
			end
			if not nonEmptyString(row.definition) then
				table.insert(errors, id .. " has no player description")
			end
		end
		if not nonEmptyString(row.label_key) then
			table.insert(errors, id .. " has no label key")
		end
		if not AVAILABILITY[row.availability] then
			table.insert(errors, id .. " has missing or invalid availability")
		elseif row.availability == "active" then
			report.active += 1
			if type(row.consumers) ~= "table" or #row.consumers == 0 then
				table.insert(errors, id .. " is active but has no consumer")
			end
		elseif row.availability == "reserved" then
			report.reserved += 1
		end
		if type(row.source) ~= "table" or #row.source == 0 then
			table.insert(errors, id .. " has no source")
		else
			for _, s in row.source do
				if not SOURCES[s] then
					table.insert(errors, id .. " has unknown source " .. tostring(s))
				end
			end
		end
		if type(row.transferable) ~= "boolean" then
			table.insert(errors, id .. " has no transferable flag")
		end
		if not nonEmptyString(row.since) then
			table.insert(errors, id .. " has no since version")
		end
		if row.availability == "retired" and row.replaced_by ~= nil and type(row.replaced_by) ~= "string" then
			table.insert(errors, id .. " has an invalid replaced_by")
		end
		if prefix == "elem" then
			if not TIERS[row.element_tier] then
				table.insert(errors, id .. " is an element without a valid element_tier")
			end
		elseif row.element_tier ~= nil or row.components ~= nil then
			table.insert(errors, id .. " is not an element but has element fields")
		end
	end

	-- Element components must exist, be elements, and not form cycles.
	for id, row in byId do
		if row.components ~= nil then
			if type(row.components) ~= "table" then
				table.insert(errors, id .. " has invalid components")
			else
				for _, c in row.components do
					local target = byId[c]
					if target == nil or target.family ~= "elem" then
						table.insert(errors, id .. " has unknown element component " .. tostring(c))
					elseif c == id then
						table.insert(errors, id .. " lists itself as a component")
					end
				end
			end
		end
		if row.replaced_by ~= nil and byId[row.replaced_by] == nil then
			table.insert(errors, id .. " is replaced by unknown tag " .. tostring(row.replaced_by))
		end
	end
	local function visit(id: string, path: { [string]: boolean }): boolean
		if path[id] then
			return true
		end
		path[id] = true
		local row = byId[id]
		if row and type(row.components) == "table" then
			for _, c in row.components do
				if type(c) == "string" and visit(c, path) then
					return true
				end
			end
		end
		path[id] = nil
		return false
	end
	for id in byId do
		if visit(id, {}) then
			table.insert(errors, "cyclic element components through " .. id)
		end
	end

	-- Aliases must point at registry IDs and must not shadow one.
	if registry.aliases ~= nil then
		if type(registry.aliases) ~= "table" then
			table.insert(errors, "aliases must be a map")
		else
			for alias, target in registry.aliases do
				if byId[alias] then
					table.insert(errors, "alias shadows a tag id: " .. tostring(alias))
				end
				if type(target) ~= "string" or byId[target] == nil then
					table.insert(
						errors,
						"alias " .. tostring(alias) .. " points at unknown tag " .. tostring(target)
					)
				end
			end
		end
	end

	-- Near-duplicates: same name in two families is allowed, but warn when names differ only by a trailing s.
	local names: { [string]: string } = {}
	local sorted: { string } = {}
	for id in byId do
		table.insert(sorted, id)
	end
	table.sort(sorted)
	for _, id in sorted do
		local name = string.match(id, "%.(.+)$") or id
		local singular = string.gsub(name, "s$", "")
		if names[singular] and names[singular] ~= id then
			table.insert(warnings, "possible near-duplicate: " .. names[singular] .. " and " .. id)
		end
		names[singular] = names[singular] or id
	end

	table.sort(errors)
	report.ok = #errors == 0
	return report
end

return schema
