--!strict
-- Predicts only the controlled character's movement (B036, spec 5.2).
-- The predicted point leads the server position by a small, bounded amount and eases back when stopped.

local predict = {}

export type State = { ox: number, oz: number, lead: number }

predict.LEAD = 0.12 -- seconds of input lead
predict.MAX = 0.6 -- tiles

function predict.new(): State
	return { ox = 0, oz = 0, lead = 0 }
end

function predict.reset(s: State)
	s.ox, s.oz, s.lead = 0, 0, 0
end

-- Returns the offset to add to the smoothed server position.
function predict.step(
	s: State,
	dx: number,
	dz: number,
	speed: number,
	serverMoving: boolean,
	dt: number
): (number, number)
	local len = math.sqrt(dx * dx + dz * dz)
	local tx, tz = 0, 0
	if len > 0.01 and speed > 0 then
		s.lead += dt
		-- If the server has not moved after the lead time, something blocks the way.
		if serverMoving or s.lead < 0.25 then
			local d = math.min(predict.MAX, speed * predict.LEAD * math.min(1, len))
			tx, tz = dx / len * d, dz / len * d
		end
	else
		s.lead = 0
	end
	local k = math.min(1, dt * 10)
	s.ox += (tx - s.ox) * k
	s.oz += (tz - s.oz) * k
	return s.ox, s.oz
end

return predict
