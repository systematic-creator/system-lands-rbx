--!strict
-- Party simulation: control mode, order execution and following (B009, spec 3.8).

local tune = require("../core/tune")
local tuning = require("../data/tuning")
local movement = require("./movement")
local orders = require("./orders")
local follow = require("./follow")

export type Member = {
	id: string,
	name: string,
	mover: movement.Mover,
	queue: orders.Queue,
	follower: follow.FollowState,
	holding: boolean,
	followTarget: string?,
	stuck: number,
	onScreen: boolean,
}

export type Notice = { type: string, [string]: any }
-- Later milestones add handlers for more order kinds. Return "done", "running" or "invalid".
export type Handler = (p: Party, m: Member, o: orders.Order, dt: number) -> string

export type Party = {
	members: { Member },
	byId: { [string]: Member },
	controlled: string?, -- nil in top-down command
	steerX: number,
	steerZ: number,
	inCombat: boolean,
	terrain: movement.Terrain,
	pather: movement.Pather,
	handlers: { [string]: Handler },
	checkMove: ((x: number, z: number) -> string?)?,
	-- Combat hooks (B037). `override` returns true when combat drives the member this step.
	override: ((m: Member, o: orders.Order?, dt: number) -> boolean)?,
	checkOrder: ((m: Member, kind: string, target: string?) -> string?)?,
}

local party = {}

local MAX_PEOPLE = tune.number(tuning, "party_max_people")
local SPREAD = tune.number(tuning, "group_spread")
local ORDER_STUCK = tune.number(tuning, "order_stuck_seconds")

function party.new(terrain: movement.Terrain, pather: movement.Pather?): Party
	return {
		members = {},
		byId = {},
		controlled = nil,
		steerX = 0,
		steerZ = 0,
		inCombat = false,
		terrain = terrain,
		pather = pather or movement.directPather(terrain),
		handlers = {},
	}
end

function party.add(p: Party, id: string, name: string, x: number, z: number): Member
	assert(#p.members < MAX_PEOPLE, "party is full")
	assert(p.byId[id] == nil, "duplicate member")
	local m: Member = {
		id = id,
		name = name,
		mover = movement.new(x, z),
		queue = orders.new(),
		follower = follow.new(),
		holding = false,
		followTarget = nil,
		stuck = 0,
		onScreen = true,
	}
	table.insert(p.members, m)
	p.byId[id] = m
	return m
end

-- Removes a companion. The leader (first member) never leaves.
function party.remove(p: Party, id: string): boolean
	local m = p.byId[id]
	if not m or p.members[1] == m then
		return false
	end
	if p.controlled == id then
		party.control(p, p.members[1].id)
	end
	table.remove(p.members, table.find(p.members, m))
	p.byId[id] = nil
	for _, o in p.members do
		if o.followTarget == id then
			o.followTarget = nil
		end
	end
	return true
end

-- Sets who is under direct control, or nil for top-down command. Positions never change here.
function party.control(p: Party, id: string?): boolean
	if id ~= nil and p.byId[id] == nil then
		return false
	end
	if p.controlled == id then
		return true
	end
	local old = if p.controlled then p.byId[p.controlled] else nil
	if old then
		old.mover.moving = false
		old.mover.sprinting = false
		follow.reset(old.follower)
	end
	p.controlled = id
	p.steerX, p.steerZ = 0, 0
	if id then
		local m = p.byId[id]
		orders.suspend(m.queue)
		movement.stop(m.mover)
		m.holding = false
		m.followTarget = nil
		m.stuck = 0
		follow.reset(m.follower)
	end
	return true
end

function party.steer(p: Party, dx: number, dz: number, sprint: boolean)
	p.steerX, p.steerZ = dx, dz
	local m = if p.controlled then p.byId[p.controlled] else nil
	if m then
		m.mover.sprinting = sprint
	end
end

function party.supports(p: Party, kind: string): boolean
	return kind == "Move" or kind == "Hold" or kind == "Follow" or p.handlers[kind] ~= nil
end

local function validate(p: Party, m: Member, kind: string, x: number?, z: number?, target: string?): string?
	if not orders.isKind(kind) then
		return "Unknown order"
	elseif not party.supports(p, kind) then
		return kind .. " is not available yet"
	elseif kind == "Move" then
		if x == nil or z == nil then
			return "Choose a place to move to"
		elseif not movement.walkable(p.terrain, x, z) then
			return "Can't walk there"
		elseif p.checkMove then
			return p.checkMove(x, z)
		end
	elseif kind == "Follow" and target ~= nil then
		if p.byId[target] == nil or target == m.id then
			return "Choose another party member to follow"
		end
	elseif p.checkOrder and p.handlers[kind] then
		return p.checkOrder(m, kind, target)
	end
	return nil
end

local function give(p: Party, m: Member, o: orders.Order, append: boolean): (boolean, string?)
	if append then
		return orders.push(m.queue, o)
	end
	if p.controlled ~= m.id then
		movement.stop(m.mover)
	end
	m.stuck = 0
	return orders.replace(m.queue, o)
end

-- `who` is a member ID or "all".
function party.order(
	p: Party,
	who: string,
	kind: string,
	x: number?,
	z: number?,
	target: string?,
	append: boolean
): (boolean, string?)
	if who ~= "all" then
		local m = p.byId[who]
		if not m then
			return false, "No such party member"
		end
		local problem = validate(p, m, kind, x, z, target)
		if problem then
			return false, problem
		end
		return give(p, m, { kind = kind, x = x, z = z, target = target, started = false }, append)
	end
	local first = if p.controlled then p.byId[p.controlled] else p.members[1]
	if not first then
		return false, "No party"
	end
	local problem = validate(p, first, kind, x, z, if kind == "Follow" then nil else target)
	if problem then
		return false, problem
	end
	local given = 0
	for i, m in p.members do
		if m.id == p.controlled then
			continue
		end
		local ox, oz = x, z
		if kind == "Move" and x and z and i > 1 then
			local angle = (i - 2) * math.pi
			local sx, sz = x + math.cos(angle) * SPREAD, z + math.sin(angle) * SPREAD + SPREAD * 0.5
			if movement.walkable(p.terrain, sx, sz) then
				ox, oz = sx, sz
			end
		end
		if not (kind == "Follow" and m == first) then
			local ok = give(p, m, {
				kind = kind,
				x = ox,
				z = oz,
				target = if kind == "Follow" then first.id else target,
				started = false,
				grouped = kind == "Move",
			}, append)
			if ok then
				given += 1
			end
		end
	end
	if given == 0 then
		return false, "Queue is full"
	end
	return true, nil
end

function party.undo(p: Party, who: string)
	for _, m in p.members do
		if who == "all" or who == m.id then
			local removed = orders.undo(m.queue)
			if removed and removed.started then
				movement.stop(m.mover)
			end
		end
	end
end

function party.clear(p: Party, who: string)
	for _, m in p.members do
		if who == "all" or who == m.id then
			orders.clear(m.queue)
			movement.stop(m.mover)
			m.stuck = 0
		end
	end
end

local function groupCap(p: Party): number
	local movers = {}
	for _, m in p.members do
		local o = orders.current(m.queue)
		if o and o.grouped and p.controlled ~= m.id then
			table.insert(movers, m.mover)
		end
	end
	return movement.groupSpeed(movers, p.terrain)
end

local function runMove(p: Party, m: Member, o: orders.Order, dt: number, cap: number): string
	local x, z = o.x, o.z
	if x == nil or z == nil then
		return "invalid"
	end
	if not o.started then
		local path = p.pather(m.mover.x, m.mover.z, x, z)
		if not path then
			return "invalid"
		end
		movement.setPath(m.mover, path)
		o.started = true
		m.holding = false
		m.stuck = 0
	end
	local speed = movement.speed(m.mover, p.terrain)
	if o.grouped and cap > 0 then
		speed = math.min(speed, cap)
	end
	local covered = movement.followPath(m.mover, speed, dt)
	if not movement.hasPath(m.mover) then
		-- After a move order the member waits there until told to follow.
		m.holding = true
		return "done"
	end
	m.stuck = if covered > 1e-6 then 0 else m.stuck + dt
	return if m.stuck >= ORDER_STUCK then "invalid" else "running"
end

local function runOrder(p: Party, m: Member, o: orders.Order, dt: number, cap: number): string
	if o.kind == "Move" then
		return runMove(p, m, o, dt, cap)
	elseif o.kind == "Hold" then
		movement.stop(m.mover)
		m.holding = true
		return "done"
	elseif o.kind == "Follow" then
		if o.target and not p.byId[o.target] then
			return "invalid"
		end
		m.holding = false
		m.followTarget = o.target
		follow.reset(m.follower)
		return "done"
	end
	local handler = p.handlers[o.kind]
	if not handler then
		return "invalid"
	end
	return handler(p, m, o, dt)
end

function party.step(p: Party, dt: number, out: { Notice })
	local cap = groupCap(p)
	local leader = if p.controlled then p.byId[p.controlled] else p.members[1]
	if p.controlled and leader and not (p.override and p.override(leader, nil, dt)) then
		movement.steer(
			leader.mover,
			p.terrain,
			p.steerX,
			p.steerZ,
			movement.speed(leader.mover, p.terrain),
			dt
		)
	end
	local slot = 0
	for _, m in p.members do
		if m.id == p.controlled then
			continue
		end
		if m ~= leader then
			slot += 1
		end
		local o = orders.current(m.queue)
		if p.override and p.override(m, o, dt) then
			continue
		end
		if o then
			local result = runOrder(p, m, o, dt, cap)
			if result == "done" then
				orders.finish(m.queue)
				table.insert(out, { type = "OrderDone", member = m.id, kind = o.kind })
			elseif result == "invalid" then
				orders.finish(m.queue)
				movement.stop(m.mover)
				m.stuck = 0
				table.insert(out, {
					type = "OrderSkipped",
					member = m.id,
					kind = o.kind,
					reason = m.name .. ": can't " .. string.lower(o.kind) .. " there",
				})
			end
			continue
		end
		local target = if m.followTarget then p.byId[m.followTarget] else leader
		if m.holding or not target or target == m then
			m.mover.moving = false
			continue
		end
		local result = follow.step(
			m.follower,
			m.mover,
			target.mover,
			math.max(slot, 1),
			p.terrain,
			p.pather,
			dt,
			p.inCombat,
			m.onScreen
		)
		if result == "rejoin" then
			table.insert(out, { type = "Rejoined", member = m.id })
		end
	end
end

return party
