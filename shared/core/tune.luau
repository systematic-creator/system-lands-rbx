--!strict
-- Tuning table access (B003). Values live in shared/data/tuning; this module reads them safely.

export type TuneValue = number | string | boolean
export type TuneTable = { [string]: TuneValue }

local tune = {}

function tune.number(values: TuneTable, key: string): number
	local value = values[key]
	assert(type(value) == "number", "tuning value is not a number: " .. key)
	return value :: number
end

function tune.boolean(values: TuneTable, key: string): boolean
	local value = values[key]
	assert(type(value) == "boolean", "tuning value is not a boolean: " .. key)
	return value :: boolean
end

function tune.string(values: TuneTable, key: string): string
	local value = values[key]
	assert(type(value) == "string", "tuning value is not a string: " .. key)
	return value :: string
end

-- Returns a copy with overrides applied. Unknown override keys are rejected so typos fail loudly.
function tune.withOverrides(values: TuneTable, overrides: TuneTable): TuneTable
	local copy: TuneTable = table.clone(values)
	for key, value in overrides do
		assert(values[key] ~= nil, "unknown tuning key: " .. key)
		assert(type(values[key]) == type(value), "tuning override has the wrong type: " .. key)
		copy[key] = value
	end
	return copy
end

return table.freeze(tune)
