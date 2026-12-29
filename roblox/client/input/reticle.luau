--!strict
-- Top-down controller cursor (B013). Positions are in tiles.

export type Reticle = { x: number, z: number, active: boolean }

local reticle = {}

reticle.SPEED = 10 -- tiles per second at full tilt and default zoom

function reticle.new(): Reticle
	return { x = 0, z = 0, active = false }
end

function reticle.place(r: Reticle, x: number, z: number)
	r.x, r.z = x, z
end

function reticle.move(r: Reticle, dx: number, dz: number, dt: number, tilesAcross: number)
	local speed = reticle.SPEED * tilesAcross / 16
	r.x += dx * speed * dt
	r.z += dz * speed * dt
end

-- Center of the tile under the cursor.
function reticle.snapped(x: number, z: number): (number, number)
	return math.floor(x) + 0.5, math.floor(z) + 0.5
end

-- How far the camera should pan to keep the cursor inside the middle of the view.
function reticle.follow(r: Reticle, cx: number, cz: number, tilesAcross: number): (number, number)
	local lim = tilesAcross * 0.3
	local dx, dz = r.x - cx, r.z - cz
	local px = if math.abs(dx) > lim then dx - math.sign(dx) * lim else 0
	local pz = if math.abs(dz) > lim then dz - math.sign(dz) * lim else 0
	return px, pz
end

-- Nearest member within `radius` tiles of a point.
function reticle.pick(
	members: { { id: string, x: number, z: number } },
	x: number,
	z: number,
	radius: number
): string?
	local best, bestD = nil, radius
	for _, m in members do
		local d = math.sqrt((m.x - x) ^ 2 + (m.z - z) ^ 2)
		if d <= bestD then
			best, bestD = m.id, d
		end
	end
	return best
end

return reticle
