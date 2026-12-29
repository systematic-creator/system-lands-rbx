--!strict
-- Follower behaviour (B009, spec 3.8): keep a slot behind the leader, repath when stuck for 5 s,
-- and rejoin beside the leader after 15 s stuck outside combat and off screen.

local tune = require("../core/tune")
local tuning = require("../data/tuning")
local movement = require("./movement")

export type FollowState = {
	stuck: number,
	sinceRepath: number,
	goalX: number?,
	goalZ: number?,
}

local follow = {}

local SPACING = tune.number(tuning, "follow_spacing")
local SLACK = tune.number(tuning, "follow_slack")
local REPATH = tune.number(tuning, "follow_repath_seconds")
local REJOIN = tune.number(tuning, "follow_rejoin_seconds")

function follow.new(): FollowState
	return { stuck = 0, sinceRepath = 0 }
end

function follow.reset(f: FollowState)
	f.stuck = 0
	f.sinceRepath = 0
	f.goalX, f.goalZ = nil, nil
end

-- Slot 1 is behind-left, 2 behind-right, 3 further back.
function follow.slot(leader: movement.Mover, slot: number, terrain: movement.Terrain): (number, number)
	local fx, fz = leader.facingX, leader.facingZ
	local side = if slot % 2 == 1 then -1 else 1
	local row = math.ceil(slot / 2)
	local back = SPACING * row
	local lateral = SPACING * 0.7 * side
	local x = leader.x - fx * back - fz * lateral
	local z = leader.z - fz * back + fx * lateral
	if movement.walkable(terrain, x, z) then
		return x, z
	end
	return leader.x, leader.z
end

-- Returns "idle", "moving", "repath" or "rejoin".
function follow.step(
	f: FollowState,
	m: movement.Mover,
	leader: movement.Mover,
	slot: number,
	terrain: movement.Terrain,
	pather: movement.Pather,
	dt: number,
	inCombat: boolean,
	onScreen: boolean
): string
	local gx, gz = follow.slot(leader, slot, terrain)
	local toLeader = movement.distance(m.x, m.z, leader.x, leader.z)
	local toGoal = movement.distance(m.x, m.z, gx, gz)
	local close = toGoal <= SLACK or (not leader.moving and toLeader <= SPACING * 1.6 and f.stuck == 0)
	if close and (not movement.hasPath(m) or toGoal <= 0.3 or not leader.moving) then
		movement.stop(m)
		follow.reset(f)
		return "idle"
	end

	local result = "moving"
	local needPath = not movement.hasPath(m) and f.stuck == 0
	if f.goalX and f.goalZ and movement.distance(f.goalX, f.goalZ, gx, gz) > 1 then
		needPath = true
	end
	if f.sinceRepath >= REPATH then
		f.sinceRepath = 0
		needPath = true
		result = "repath"
	end
	if needPath then
		f.goalX, f.goalZ = gx, gz
		local path = pather(m.x, m.z, gx, gz)
		if path then
			movement.setPath(m, path)
		else
			movement.stop(m)
		end
	end

	-- Catch up gently when far behind.
	local speed = math.max(movement.speed(m, terrain), movement.speed(leader, terrain))
	if toLeader > SPACING * 3 then
		speed *= 1.25
	end
	local covered = movement.followPath(m, speed, dt)
	if covered > 1e-6 then
		f.stuck = 0
		f.sinceRepath = 0
		return result
	end
	f.stuck += dt
	f.sinceRepath += dt
	if f.stuck >= REJOIN - 1e-6 and not inCombat and not onScreen then
		m.x, m.z = gx, gz
		movement.stop(m)
		follow.reset(f)
		return "rejoin"
	end
	return result
end

return follow
