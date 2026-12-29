--!strict
-- Shared alert calls (B123, spec 3.22).

local data = require("../../data/actions")
local actions = require("../combat/actions")
local notice = require("./notice")
local noise = require("./noise")
local knockout = require("./knockout")

local alerts = {}
local A = data.alert

-- Starts a call for anyone newly Alerted and resolves calls that finish.
function alerts.step(arena: any, dt: number, maxActive: number, engaged: () -> number)
	local s = arena.stealth
	for _, e in arena.list do
		if e.side == "foe" and e.meter then
			local now = e.state == "up" and e.hostile and e.meter.state == "Alerted"
			if now and not e.called then
				e.called = true
				s.calls[e.id] = { left = A.seconds, x = e.meter.x, z = e.meter.z, tgt = e.focus }
			elseif not now and not (e.state == "up" and notice.alert(e.meter)) then
				e.called = nil
			end
		end
	end
	for id, c in s.calls do
		local e = arena.byId[id]
		if not e or e.state ~= "up" or e.status.active["status.stunned"] or not notice.alert(e.meter) then
			s.calls[id] = nil
			continue
		end
		c.left -= dt
		if c.left <= 1e-6 then
			s.calls[id] = nil
			alerts.spread(arena, e, c, maxActive, engaged)
		end
	end
end

function alerts.spread(arena: any, e: any, c: any, maxActive: number, engaged: () -> number): number
	local n = 0
	for _, o in arena.list do
		if
			o ~= e
			and o.side == "foe"
			and o.hostile
			and o.state == "up"
			and knockout.group(o) == knockout.group(e)
			and not notice.alert(o.meter)
			and actions.dist(e, o) <= A.radius
			and noise.hears(arena, { mover = o.mover, hearing = 1 }, e.mover.x, e.mover.z, A.radius)
			and engaged() < maxActive
		then
			notice.search(o.meter, A.meter, c.x, c.z)
			o.focus, o.waking, o.act = c.tgt, nil, nil
			n += 1
		end
	end
	if n > 0 then
		table.insert(arena.stealth.out, { type = "AlertCall", id = e.id })
	end
	return n
end

return alerts
