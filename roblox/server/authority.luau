--!strict
-- Server authority over incoming commands (B036, spec 5.2): rate limit, validation and ownership.

local authority = {}

export type Gate = { limit: number, windows: { [any]: { start: number, count: number } } }

function authority.new(limit: number): Gate
	return { limit = limit, windows = {} }
end

-- At most `limit` commands in any one-second window.
function authority.allow(g: Gate, who: any, now: number): boolean
	local w = g.windows[who]
	if w == nil or now - w.start >= 1 then
		g.windows[who] = { start = now, count = 1 }
		return true
	end
	if w.count >= g.limit then
		return false
	end
	w.count += 1
	return true
end

function authority.forget(g: Gate, who: any)
	g.windows[who] = nil
end

-- Only the owner drives the session, and only the server advances it.
function authority.mayPlay(isOwner: boolean, hasPlay: boolean, kind: string): boolean
	return isOwner and hasPlay and kind ~= "AdvanceSteps"
end

return authority
