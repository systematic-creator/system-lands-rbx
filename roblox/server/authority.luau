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

-- A second, slower limit for commands that touch storage or rebuild the world.
authority.COOLDOWN = {
	CreateWorld = 1,
	OpenWorld = 0.5,
	DeleteWorld = 1,
	RestoreWorld = 1,
	SaveNow = 3,
	RequestBuildInfo = 1,
	TestFight = 0.5,
	TestGrant = 0.2,
	Trade = 0.1,
	Talk = 0.1,
} :: { [string]: number }

export type Cooldowns = { [string]: number }

function authority.cooled(c: Cooldowns, kind: string, now: number): boolean
	local gap = authority.COOLDOWN[kind]
	if not gap then
		return true
	end
	local last = c[kind]
	if last and now - last < gap then
		return false
	end
	c[kind] = now
	return true
end

-- The first player owns the server. Ownership passes on only when that player leaves.
function authority.claim(current: any, joiner: any): any
	return current or joiner
end

-- A client may not claim a member right beside the controlled one is out of view.
function authority.trustedVisibility(claimed: boolean, distance: number?): boolean
	if not claimed and distance ~= nil and distance < 2 then
		return true
	end
	return claimed
end

return authority
