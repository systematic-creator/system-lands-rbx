--!strict
-- Events are the only outputs of the session (B006). Payloads are plain data.

export type Event = {
	type: string,
	[string]: any,
}

local events = {}

function events.buildInfo(info: {
	label: string,
	tagTotal: number,
	tagActive: number,
	tagReserved: number,
	tagFamilies: number,
	studsPerTile: number,
}): Event
	return {
		type = "BuildInfo",
		label = info.label,
		tagTotal = info.tagTotal,
		tagActive = info.tagActive,
		tagReserved = info.tagReserved,
		tagFamilies = info.tagFamilies,
		studsPerTile = info.studsPerTile,
	}
end

function events.commandRejected(commandType: string?, reason: string): Event
	return { type = "CommandRejected", commandType = commandType or "?", reason = reason }
end

function events.stepsAdvanced(simSeconds: number, steps: number): Event
	return { type = "StepsAdvanced", simSeconds = simSeconds, steps = steps }
end

return events
