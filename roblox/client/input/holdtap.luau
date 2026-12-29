--!strict
-- Tells a tap from a hold on one button (D63: a tap on D-pad up opens the pack, a hold of about
-- 0.5 s opens the game menu). Pure logic: the caller passes the time in seconds.

export type Tracker = {
	threshold: number,
	pressedAt: number?,
	held: boolean, -- the hold already fired for this press
}

local holdtap = {}

holdtap.HOLD_SECONDS = 0.5

function holdtap.new(threshold: number?): Tracker
	return { threshold = threshold or holdtap.HOLD_SECONDS, pressedAt = nil, held = false }
end

function holdtap.press(t: Tracker, now: number)
	t.pressedAt = now
	t.held = false
end

-- Call while the button is down. Returns true once, when the hold reaches the threshold.
function holdtap.update(t: Tracker, now: number): boolean
	if t.pressedAt and not t.held and now - t.pressedAt >= t.threshold then
		t.held = true
		return true
	end
	return false
end

-- Call when the button is let go. Returns "tap" for a short press, "hold" if the hold was reached
-- but never reported by update, or nil if the hold already fired or nothing was pressed.
function holdtap.release(t: Tracker, now: number): string?
	local at = t.pressedAt
	t.pressedAt = nil
	if not at then
		return nil
	end
	if t.held then
		t.held = false
		return nil
	end
	if now - at >= t.threshold then
		return "hold"
	end
	return "tap"
end

-- Forget the current press without reporting anything (for example when a menu opens).
function holdtap.cancel(t: Tracker)
	t.pressedAt = nil
	t.held = false
end

function holdtap.isDown(t: Tracker): boolean
	return t.pressedAt ~= nil
end

return holdtap
