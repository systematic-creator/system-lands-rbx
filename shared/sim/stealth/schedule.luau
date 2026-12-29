--!strict
-- Detection scheduling and downgrade levels (B123, spec 3.22). Rates change; ranges and fill never do.

local movement = require("../movement")
local notice = require("./notice")

local schedule = {}
schedule.NEAR, schedule.FAR = 16, 32
schedule.PER_FRAME = 4

-- Updates per second for one observer.
function schedule.rate(
	dist: number,
	engaged: boolean,
	tier: string?,
	level: number?,
	idlePeaceful: boolean?
): number
	local lv = level or 0
	if (tier or "full") ~= "full" then
		return 0
	elseif engaged or dist <= schedule.NEAR then
		return if idlePeaceful and lv >= 2 then 2.5 else 5
	elseif dist <= schedule.FAR then
		return if lv >= 1 then 1 else 2
	end
	return 0
end

function schedule.distance(arena: any, e: any): number
	local best = math.huge
	for _, o in arena.list do
		if o.side == "party" then
			best = math.min(best, movement.distance(e.mover.x, e.mover.z, o.mover.x, o.mover.z))
		end
	end
	return best
end

-- Runs due observers, the most overdue first, at most 4 per step.
function schedule.step(arena: any, dt: number, perceive: (any, any, number) -> ())
	local due = {}
	local level = arena.stealth.level or 0
	for i, e in arena.list do
		if e.side == "foe" and e.hostile and e.state == "up" and (e.tier or "full") == "full" then
			local hz = schedule.rate(schedule.distance(arena, e), notice.alert(e.meter), e.tier, level)
			if hz > 0 then
				-- Stagger new observers across the interval.
				e.sense = (e.sense or (i % 2) * 0.1) + dt
				if e.sense >= 1 / hz - 1e-6 then
					table.insert(due, e)
				end
			else
				e.sense = 0
			end
		end
	end
	if #due > schedule.PER_FRAME then
		table.sort(due, function(a, b)
			return a.sense > b.sense
		end)
	end
	for i = 1, math.min(#due, schedule.PER_FRAME) do
		local e = due[i]
		perceive(arena, e, e.sense)
		e.sense = 0
	end
end

-- Downgrade governor. `over` is detection above 0.5 ms; `aiMs` is total AI time.
function schedule.governor(): any
	return { level = 0, over = 0, under = 0 }
end

function schedule.govern(g: any, dt: number, detectMs: number, aiMs: number): number
	if detectMs > 0.5 then
		g.over += dt
		g.under = 0
		if g.level == 0 and g.over >= 1 then
			g.level, g.over = 1, 0
		elseif g.level == 1 and g.over >= 2 then
			g.level, g.over = 2, 0
		end
	else
		g.over = 0
		if g.level > 0 and aiMs < 2.5 then
			g.under += dt
			if g.under >= 5 then
				g.level -= 1
				g.under = 0
			end
		else
			g.under = 0
		end
	end
	return g.level
end

return schedule
