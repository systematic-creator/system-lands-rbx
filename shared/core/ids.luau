--!strict
-- Stable internal ID allocation (B002). IDs are never reused or renumbered.

export type IdState = {
	next_id: number,
}

local ids = {}

function ids.new(startAt: number?): IdState
	local first = startAt or 1
	assert(first >= 1 and first % 1 == 0, "ids.new: start must be a positive integer")
	return { next_id = first }
end

-- Allocates the next numeric ID and advances the counter.
function ids.allocate(state: IdState): number
	local id = state.next_id
	state.next_id += 1
	return id
end

-- Formats a numeric ID with a kind prefix, for example ids.format("npc", 12) == "npc_12".
function ids.format(kind: string, id: number): string
	assert(#kind > 0, "ids.format: kind must not be empty")
	assert(id >= 1 and id % 1 == 0, "ids.format: id must be a positive integer")
	return kind .. "_" .. tostring(id)
end

return ids
