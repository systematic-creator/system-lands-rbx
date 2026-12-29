--!strict
-- Play state attached to a session: clock, party and the commands that drive them (B015 wiring).
-- Later milestones add their own command handlers and per-step hooks here.

local clock = require("../sim/time")
local movement = require("../sim/movement")
local party = require("../sim/party")
local guard = require("../core/guard")

export type Event = { type: string, [string]: any }
export type CommandHandler = (cmd: any, out: { Event }) -> (boolean, string?)
export type StepHook = (dt: number, out: { Event }) -> ()

export type Play = {
	clock: clock.Clock,
	party: party.Party,
	commands: { [string]: CommandHandler },
	hooks: { StepHook },
	extra: { [string]: any },
	snapshotParts: { [string]: () -> any },
	guard: guard.Guard?, -- set by the host; tests leave it nil so errors surface
}

local play = {}

function play.new(terrain: movement.Terrain, pather: movement.Pather?): Play
	local st: Play = {
		clock = clock.new(),
		party = party.new(terrain, pather),
		commands = {},
		hooks = {},
		extra = {},
		snapshotParts = {},
	}
	local c = st.commands
	c.SetSpeed = function(cmd)
		if not clock.setSpeed(st.clock, cmd.speed) then
			return false, "That speed is not available"
		end
		return true, nil
	end
	c.TogglePause = function()
		clock.togglePause(st.clock)
		return true, nil
	end
	c.SetControl = function(cmd)
		local wasCommand = st.party.controlled == nil
		if not party.control(st.party, cmd.member) then
			return false, "No such party member"
		end
		-- Returning to direct control resumes time (spec 3.8).
		if wasCommand and cmd.member ~= nil and clock.isPaused(st.clock) then
			clock.resume(st.clock)
		end
		return true, nil
	end
	c.Steer = function(cmd)
		party.steer(st.party, cmd.dx, cmd.dz, cmd.sprint == true)
		return true, nil
	end
	c.IssueOrder = function(cmd)
		return party.order(st.party, cmd.member, cmd.kind, cmd.x, cmd.z, cmd.target, cmd.append == true)
	end
	c.UndoOrder = function(cmd)
		party.undo(st.party, cmd.member)
		return true, nil
	end
	c.ClearOrders = function(cmd)
		party.clear(st.party, cmd.member)
		return true, nil
	end
	c.SetOnScreen = function(cmd)
		local m = st.party.byId[cmd.member]
		if not m then
			return false, "No such party member"
		end
		m.onScreen = cmd.visible
		return true, nil
	end
	return st
end

local HOOK_NAMES: { string } = {}
for i = 1, 32 do
	HOOK_NAMES[i] = "system " .. i
end

function play.step(st: Play, dt: number, out: { Event })
	clock.advance(st.clock, dt)
	local g = st.guard
	if g then
		guard.frame(g, "movement", party.step, st.party, dt, out)
		for i, hook in st.hooks do
			guard.frame(g, HOOK_NAMES[i] or "system", hook, dt, out)
		end
		return
	end
	party.step(st.party, dt, out)
	for _, hook in st.hooks do
		hook(dt, out)
	end
end

local function r(n: number): number
	return math.floor(n * 100 + 0.5) / 100
end

function play.snapshot(st: Play): Event
	local members = {}
	for _, m in st.party.members do
		local queue = {}
		for _, o in m.queue.items do
			table.insert(queue, { kind = o.kind, x = o.x, z = o.z, target = o.target, started = o.started })
		end
		table.insert(members, {
			id = m.id,
			name = m.name,
			x = r(m.mover.x),
			z = r(m.mover.z),
			fx = r(m.mover.facingX),
			fz = r(m.mover.facingZ),
			moving = m.mover.moving,
			holding = m.holding,
			orders = queue,
		})
	end
	local snap: Event = {
		type = "Snapshot",
		elapsed = r(st.clock.elapsed),
		speed = st.clock.speed,
		controlled = st.party.controlled,
		members = members,
	}
	for key, fn in st.snapshotParts do
		if st.guard then
			local ok, part = pcall(fn)
			if ok then
				snap[key] = part
			else
				guard.record(st.guard, "snapshot " .. key, part)
			end
		else
			snap[key] = fn()
		end
	end
	return snap
end

return play
