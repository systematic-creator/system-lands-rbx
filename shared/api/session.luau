--!strict
-- Session: holds simulation state, takes commands and returns events (B006).
-- Time and content are injected. No engine APIs are used here.

local commands = require("./commands")
local events = require("./events")
local rng = require("../core/rng")
local ids = require("../core/ids")
local fixed_step = require("../core/fixed_step")
local scheduler = require("../core/scheduler")
local tags = require("../core/tags")
local tune = require("../core/tune")
local tagSchema = require("../schema/tags")
local play = require("./play")
local guard = require("../core/guard")

export type Content = {
	registry: any,
	tuning: tune.TuneTable,
}

export type Options = {
	seed: number?,
	buildLabel: string?,
}

export type Session = {
	seed: number,
	buildLabel: string,
	simSeconds: number,
	steps: number,
	streams: { [string]: rng.Stream },
	ids: ids.IdState,
	scheduler: scheduler.Scheduler,
	accumulator: fixed_step.Accumulator,
	tagIndex: tags.Index,
	tagFamilies: number,
	tuning: tune.TuneTable,
	play: play.Play?,
}

local session = {}

local DEFAULT_LABEL = "System Lands S0 foundation"

-- Creates a session. Fails if the tag registry does not validate, so a bad registry never starts a world.
function session.new(content: Content, options: Options?): Session
	local opts: Options = options or {}
	local report = tagSchema.validateRegistry(content.registry)
	if not report.ok then
		error("tag registry failed validation: " .. table.concat(report.errors, "; "), 0)
	end
	local seed = opts.seed or 1
	local index = tags.buildIndex(content.registry)
	return {
		seed = seed,
		buildLabel = opts.buildLabel or DEFAULT_LABEL,
		simSeconds = 0,
		steps = 0,
		streams = rng.newStreams(seed),
		ids = ids.new(),
		scheduler = scheduler.new(),
		accumulator = fixed_step.new(),
		tagIndex = index,
		tagFamilies = report.families,
		tuning = content.tuning,
		play = nil,
	}
end

function session.buildInfo(s: Session): events.Event
	local index = s.tagIndex
	local label = string.format(
		"%s | tags: %d (%d active, %d reserved)",
		s.buildLabel,
		index.total,
		index.active,
		index.reserved
	)
	return events.buildInfo({
		label = label,
		tagTotal = index.total,
		tagActive = index.active,
		tagReserved = index.reserved,
		tagFamilies = s.tagFamilies,
		studsPerTile = tune.number(s.tuning, "studs_per_tile"),
	})
end

-- Runs a number of fixed steps. Later milestones run movement, combat and detection here.
local NONE: { scheduler.Scheduled } = {}

local function runSteps(s: Session, count: number, out: { events.Event })
	local dt = 1 / tune.number(s.tuning, "fixed_step_hz")
	local st = s.play
	if st then
		-- Pause runs no steps; faster speeds run several fixed steps per tick.
		count *= st.clock.speed
	end
	for _ = 1, count do
		if st then
			play.step(st, dt, out :: any)
		end
		s.steps += 1
		s.simSeconds = s.steps * dt
		local due = if #s.scheduler.entries > 0 then scheduler.popDue(s.scheduler, s.simSeconds) else NONE
		for _, entry in due do
			table.insert(out, { type = "Scheduled", kind = entry.kind, at = entry.at })
		end
	end
end

-- Applies commands in order and returns the events they produced.
function session.apply(s: Session, list: { any }): { events.Event }
	local out: { events.Event } = {}
	for _, command in list do
		local ok, reason = commands.validate(command)
		if not ok then
			local commandType = if type(command) == "table" and type(command.type) == "string"
				then command.type
				else nil
			table.insert(out, events.commandRejected(commandType, reason or "invalid command"))
			continue
		end
		if command.type == "RequestBuildInfo" then
			table.insert(out, session.buildInfo(s))
		elseif command.type == "AdvanceSteps" then
			runSteps(s, command.steps, out)
			table.insert(out, events.stepsAdvanced(s.simSeconds, command.steps))
		else
			local handler = if s.play then s.play.commands[command.type] else nil
			if not handler then
				table.insert(out, events.commandRejected(command.type, "Not available right now"))
			else
				local done: boolean, why: string?
				local g = (s.play :: play.Play).guard
				if g then
					local ran, a, b = pcall(handler, command, out :: any)
					if ran then
						done, why = a, b
					else
						guard.record(g, "command " .. command.type, a)
						done, why = false, "That didn't work. Try again."
					end
				else
					done, why = handler(command, out :: any)
				end
				if not done then
					table.insert(out, events.commandRejected(command.type, why or "rejected"))
				end
			end
		end
	end
	return out
end

-- Advances by elapsed real seconds through the fixed-step accumulator.
function session.advance(s: Session, elapsed: number): { events.Event }
	local out: { events.Event } = {}
	local count = fixed_step.advance(s.accumulator, elapsed)
	if count > 0 then
		runSteps(s, count, out)
	end
	return out
end

return session
