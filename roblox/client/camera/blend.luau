--!strict
-- Pure camera math (B010): view blending, zoom and pan limits. No engine APIs, so it runs under Lune.

export type Blend = { t: number, duration: number }
export type Point = { x: number, z: number }

local blend = {}

blend.MAX_SECONDS = 0.5 -- spec 3.8

function blend.new(duration: number): Blend
	return { t = 1, duration = math.clamp(duration, 0, blend.MAX_SECONDS) }
end

function blend.start(b: Blend)
	b.t = if b.duration <= 0 then 1 else 0
end

-- Advances and returns the eased weight of the new view (0..1).
function blend.step(b: Blend, dt: number): number
	if b.t < 1 then
		b.t = math.min(1, b.t + dt / b.duration)
	end
	return b.t * b.t * (3 - 2 * b.t)
end

function blend.done(b: Blend): boolean
	return b.t >= 1
end

-- Distance from the focus at which `tiles` tiles fill the horizontal view.
function blend.distanceFor(tiles: number, studs: number, verticalFovDeg: number, aspect: number): number
	local half = tiles * studs / 2
	local tanH = math.tan(math.rad(verticalFovDeg) / 2) * aspect
	return half / tanH
end

function blend.snapYaw(yaw: number): number
	local q = math.pi / 2
	return math.floor(yaw / q + 0.5) * q
end

-- Keeps a pan point within `limit` tiles of the nearest party member.
function blend.clampPan(x: number, z: number, members: { Point }, limit: number): (number, number)
	local best: Point? = nil
	local bestD = math.huge
	for _, m in members do
		local d = math.sqrt((m.x - x) ^ 2 + (m.z - z) ^ 2)
		if d < bestD then
			best, bestD = m, d
		end
	end
	if not best or bestD <= limit then
		return x, z
	end
	return best.x + (x - best.x) / bestD * limit, best.z + (z - best.z) / bestD * limit
end

-- Converts stick input (right, forward) into world (x, z) for a camera yaw. Yaw 0 looks toward -Z.
function blend.toWorld(yaw: number, right: number, forward: number): (number, number)
	local c, s = math.cos(yaw), math.sin(yaw)
	return right * c - forward * s, -right * s - forward * c
end

return blend
