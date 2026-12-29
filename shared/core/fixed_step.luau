--!strict
-- Fixed-step accumulator for the 10 Hz simulation step (B002, spec 5.2).
-- The caller passes elapsed real seconds; this module never reads a clock.

local fixed_step = {}

fixed_step.HZ = 10
fixed_step.DT = 1 / 10
-- Upper bound on steps run for one call, so a long stall cannot cause a spiral of death.
fixed_step.MAX_STEPS_PER_CALL = 5

export type Accumulator = {
	pending: number,
	steps: number,
	dropped: number,
}

function fixed_step.new(): Accumulator
	return { pending = 0, steps = 0, dropped = 0 }
end

-- Adds elapsed seconds and returns how many fixed steps should run now.
function fixed_step.advance(acc: Accumulator, elapsed: number): number
	if elapsed ~= elapsed or elapsed <= 0 then
		return 0
	end
	acc.pending += elapsed
	local steps = math.floor(acc.pending / fixed_step.DT + 1e-9)
	if steps <= 0 then
		return 0
	end
	acc.pending -= steps * fixed_step.DT
	if acc.pending < 0 then
		acc.pending = 0
	end
	if steps > fixed_step.MAX_STEPS_PER_CALL then
		acc.dropped += steps - fixed_step.MAX_STEPS_PER_CALL
		steps = fixed_step.MAX_STEPS_PER_CALL
	end
	acc.steps += steps
	return steps
end

-- Fraction of the next step already elapsed, for client interpolation (0 to 1).
function fixed_step.alpha(acc: Accumulator): number
	return math.clamp(acc.pending / fixed_step.DT, 0, 1)
end

return fixed_step
