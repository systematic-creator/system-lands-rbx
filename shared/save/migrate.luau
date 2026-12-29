--!strict
-- Step-by-step save migration and the full load preparation (B019, R41 section 6).
-- Everything happens on a copy in memory; nothing is written here.

local schema = require("../schema/save")
local codec = require("./codec")
local tagalias = require("./tagalias")

export type Steps = { [number]: (payload: any) -> any }

local migrate = {}

-- steps[n] turns schema n into n + 1. Schema 1 is the first released version.
migrate.STEPS = {} :: Steps

function migrate.run(payload: any, from: number, to: number, steps: Steps?): (any, string?)
	local table_ = steps or migrate.STEPS
	if from > to then
		return nil, "save is newer than this version"
	end
	local p = codec.copy(payload)
	for v = from, to - 1 do
		local step = table_[v]
		if not step then
			return nil, "no migration from schema " .. v
		end
		local ok, out = pcall(step, p)
		if not ok or type(out) ~= "table" then
			return nil, "migration from schema " .. v .. " failed"
		end
		p = out
	end
	return p, nil
end

-- Migrates, resolves tag aliases and validates. Returns the payload and whether it changed.
function migrate.prepare(payload: any, from: number, index: any, steps: Steps?): (any, any)
	local p, err = migrate.run(payload, from, schema.VERSION, steps)
	if not p then
		return nil, err
	end
	local changed = tagalias.apply(p, index)
	local ok, why = schema.validate(p, index)
	if not ok then
		return nil, why
	end
	-- Records written before D62 load PERCEPTION at 5 (B136).
	for _, c in p.characters do
		if c.stats and c.stats.PERCEPTION == nil then
			c.stats.PERCEPTION = 5
		end
	end
	return p, from ~= schema.VERSION or changed > 0
end

return migrate
