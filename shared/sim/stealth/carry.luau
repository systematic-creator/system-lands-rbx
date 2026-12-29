--!strict
-- Carrying and setting down knocked-out people (B133, spec 3.22, D60).

local data = require("../../data/actions")
local movement = require("../movement")
local actions = require("../combat/actions")
local sight = require("./sight")

local carry = {}

function carry.check(arena: any, f: any, t: any): string?
	if f.carrying then
		return "Already carrying someone"
	elseif not t or t.state ~= "ko" then
		return "No one to pick up"
	elseif t.carriedBy then
		return "Someone is already carrying them"
	elseif f.state ~= "up" or f.act then
		return "Not ready"
	elseif actions.dist(f, t) > data.reach + 1e-6 then
		return "Get closer"
	elseif math.abs((f.y or 0) - (t.y or 0)) > 0.5 then
		return "Out of reach"
	elseif sight.crosses(arena.field.blocks, f.mover.x, f.mover.z, t.mover.x, t.mover.z, false) then
		return "Something is in the way"
	end
	for _, o in arena.list do
		if o.act and o.act.kind == "pickup" and o.act.target == t.id then
			return "Someone is already doing that"
		end
	end
	return nil
end

function carry.nearest(arena: any, f: any, range: number): any
	local best, bd = nil, range
	for _, t in arena.list do
		if t.state == "ko" and not t.carriedBy and actions.dist(f, t) <= bd then
			best, bd = t, actions.dist(f, t)
		end
	end
	return best
end

function carry.start(arena: any, f: any, t: any): (boolean, string?)
	local why = carry.check(arena, f, t)
	if why then
		return false, why
	end
	movement.stop(f.mover)
	f.blocking = false
	f.act = { kind = "pickup", target = t.id, left = data.pickup.seconds, total = data.pickup.seconds }
	return true, nil
end

function carry.attach(f: any, t: any)
	f.carrying, t.carriedBy = t.id, f.id
	f.mover.carrying, f.mover.sprinting = true, false
	carry.follow(f, t)
end

function carry.follow(f: any, t: any)
	t.mover.x, t.mover.z = f.mover.x, f.mover.z
	t.mover.facingX, t.mover.facingZ = f.mover.facingX, f.mover.facingZ
end

function carry.finish(arena: any, f: any, act: any)
	local t = arena.byId[act.target]
	if t and t.state == "ko" and not t.carriedBy and not f.carrying then
		carry.attach(f, t)
		table.insert(arena.stealth.out, { type = "PickedUp", id = f.id, target = t.id })
	end
end

function carry.startDown(f: any): (boolean, string?)
	if not f.carrying then
		return false, "Not carrying anyone"
	elseif f.act then
		return false, "Not ready"
	end
	movement.stop(f.mover)
	f.act =
		{ kind = "setdown", target = f.carrying, left = data.setdown.seconds, total = data.setdown.seconds }
	return true, nil
end

-- A free point beside the carrier, in front when possible.
function carry.spot(arena: any, f: any): (number, number)
	local m = f.mover
	local base = math.atan2(m.facingZ, m.facingX)
	for i = 0, 7 do
		local a = base + i * math.pi / 4
		local x, z = m.x + math.cos(a) * 0.9, m.z + math.sin(a) * 0.9
		if movement.walkable(arena.terrain, x, z) and movement.lineClear(arena.terrain, m.x, m.z, x, z) then
			return x, z
		end
	end
	return m.x, m.z
end

-- Puts the carried person down at once.
function carry.release(arena: any, f: any): boolean
	local id = f.carrying
	if not id then
		return false
	end
	f.carrying, f.mover.carrying = nil, nil
	if f.act and f.act.kind == "setdown" then
		f.act = nil
	end
	local t = arena.byId[id]
	if t then
		t.carriedBy = nil
		t.mover.x, t.mover.z = carry.spot(arena, f)
		table.insert(arena.stealth.out, { type = "SetDown", id = f.id, target = id })
	end
	return true
end

function carry.step(arena: any)
	for _, f in arena.list do
		if f.carrying then
			local t = arena.byId[f.carrying]
			if not t or t.state ~= "ko" or f.state ~= "up" or f.dodgeLeft > 0 then
				carry.release(arena, f)
			else
				carry.follow(f, t)
			end
		end
	end
end

return carry
