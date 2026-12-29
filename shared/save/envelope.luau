--!strict
-- World root envelope (B019, spec 3.17 and 5.3). Writes inline only; reads inline and split.
-- The payload is stored as canonical JSON text with a checksum, so a damaged or partial value is detected.

local tune = require("../core/tune")
local tuning = require("../data/tuning")
local schema = require("../schema/save")
local codec = require("./codec")

local envelope = {}

envelope.VERSIONS = table.freeze({ content = 1, gen_world = 1, gen_npc = 1, topology = 1 })

function envelope.key(worldId: string, suffix: string?): string
	assert(schema.validWorldId(worldId), "invalid world id")
	return "w_" .. worldId .. (if suffix then "_" .. suffix else "")
end

-- Builds an inline root. Returns the root and its size in bytes, or nil and a reason.
function envelope.pack(
	worldId: string,
	owner: number,
	generation: number,
	payload: any,
	lock: any?
): (any, any)
	local ok, text = pcall(codec.encode, payload)
	if not ok then
		return nil, tostring(text)
	end
	if #text >= tune.number(tuning, "save_inline_limit") then
		return nil, "save is too large for an inline write"
	end
	return {
		schema = schema.VERSION,
		content = envelope.VERSIONS.content,
		gen_world = envelope.VERSIONS.gen_world,
		gen_npc = envelope.VERSIONS.gen_npc,
		topology = envelope.VERSIONS.topology,
		world_id = worldId,
		owner = owner,
		lock = lock,
		generation = generation,
		payload = text,
		checksum = codec.checksum(text),
	},
		#text
end

function envelope.overBudget(bytes: number): boolean
	return bytes > tune.number(tuning, "save_target_bytes")
end

-- Checks the root's outer fields. Returns nil or (kind, reason) where kind is "corrupt" or "incompatible".
function envelope.check(root: any, worldId: string, owner: number): (string?, string?)
	if type(root) ~= "table" or type(root.schema) ~= "number" or type(root.generation) ~= "number" then
		return "corrupt", "damaged save header"
	end
	if root.world_id ~= worldId or root.owner ~= owner then
		return "incompatible", "this save belongs to another world or player"
	end
	if root.schema > schema.VERSION then
		return "incompatible", "this save was made by a newer version"
	end
	for k, v in envelope.VERSIONS do
		if type(root[k]) ~= "number" then
			return "corrupt", "damaged save header"
		elseif root[k] > v then
			return "incompatible", "this save was made by a newer version"
		end
	end
	return nil, nil
end

local function open(text: any, sum: any): (any, string?)
	if type(text) ~= "string" or codec.checksum(text) ~= sum then
		return nil, "save checksum mismatch"
	end
	local p, err = codec.decode(text)
	if type(p) ~= "table" then
		return nil, err or "corrupt save payload"
	end
	return p, nil
end

-- Reads the payload. `fetch(key)` returns (ok, value) for split sections.
-- On failure returns nil, kind ("corrupt" or "readfail") and a reason.
function envelope.unpack(root: any, fetch: ((string) -> (boolean, any))?): (any, string?, string?)
	if root.manifest == nil then
		local p, err = open(root.payload, root.checksum)
		if not p then
			return nil, "corrupt", err
		end
		return p, nil, nil
	end
	if type(root.manifest) ~= "table" or #root.manifest == 0 or not fetch then
		return nil, "corrupt", "bad split manifest"
	end
	local merged = {}
	for _, ref in root.manifest do
		if type(ref) ~= "table" or type(ref.key) ~= "string" then
			return nil, "corrupt", "bad split manifest"
		end
		local ok, sec = fetch(ref.key)
		if not ok then
			return nil, "readfail", "could not read part of the save"
		end
		if
			type(sec) ~= "table"
			or sec.world_id ~= root.world_id
			or sec.section ~= ref.section
			or sec.generation ~= ref.generation
			or sec.schema ~= root.schema
			or sec.checksum ~= ref.checksum
		then
			return nil, "corrupt", "save section does not match"
		end
		local part, err = open(sec.payload, sec.checksum)
		if not part then
			return nil, "corrupt", err
		end
		for k, v in part do
			if merged[k] ~= nil then
				return nil, "corrupt", "duplicate collection in split save"
			end
			merged[k] = v
		end
	end
	return merged, nil, nil
end

return envelope
