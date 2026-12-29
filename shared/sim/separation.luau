--!strict
-- Keeps standing fighters from standing inside each other (playtest fixes, 12/29).
-- Movers that close in stop at melee range instead of overlapping. Fallen, knocked-out
-- and carried bodies are ignored, so they never block or push anyone.

local movement = require("./movement")

local separation = {}

-- Center distance in tiles. Melee range is 1.5, so attacks still reach.
separation.MIN = 1.0

local function standing(f: any): boolean
	return f.state == "up" and f.ko == nil and f.carriedBy == nil
end

local function radius(f: any): number
	if f.shape == "big" then
		return 0.7
	elseif f.shape == "beast" then
		return 0.55
	end
	return 0.5
end

local function tryMove(arena: any, f: any, x: number, z: number): boolean
	if movement.walkable(arena.terrain, x, z) then
		f.mover.x, f.mover.z = x, z
		return true
	end
	return false
end

-- Pushes overlapping standing fighters apart. Returns how many pairs were separated.
function separation.apply(arena: any): number
	local list = {}
	for _, f in arena.list do
		if standing(f) then
			table.insert(list, f)
		end
	end
	table.sort(list, function(a, b)
		return tostring(a.id) < tostring(b.id)
	end)
	local fixed = 0
	for _ = 1, 3 do
		local any = false
		for i = 1, #list do
			local a = list[i]
			for j = i + 1, #list do
				local b = list[j]
				local dx, dz = b.mover.x - a.mover.x, b.mover.z - a.mover.z
				local d = math.sqrt(dx * dx + dz * dz)
				local minD = math.max(separation.MIN, radius(a) + radius(b))
				if d < minD - 1e-6 then
					any = true
					fixed += 1
					local nx, nz
					if d < 1e-4 then
						-- Same spot: pick a stable direction from the ids.
						local k = (#tostring(a.id) * 7 + #tostring(b.id) * 3) % 8
						nx, nz = math.cos(k * math.pi / 4), math.sin(k * math.pi / 4)
					else
						nx, nz = dx / d, dz / d
					end
					local push = minD - d
					-- The one that is moving gives way first; otherwise split the push.
					local aMoves, bMoves = a.mover.moving == true, b.mover.moving == true
					local shareA = if aMoves and not bMoves then 1 elseif bMoves and not aMoves then 0 else 0.5
					local ax, az = a.mover.x - nx * push * shareA, a.mover.z - nz * push * shareA
					local bx, bz = b.mover.x + nx * push * (1 - shareA), b.mover.z + nz * push * (1 - shareA)
					local okA = shareA == 0 or tryMove(arena, a, ax, az)
					local okB = shareA == 1 or tryMove(arena, b, bx, bz)
					if not okA and shareA < 1 then
						tryMove(arena, b, b.mover.x + nx * push * shareA, b.mover.z + nz * push * shareA)
					end
					if not okB and shareA > 0 then
						tryMove(
							arena,
							a,
							a.mover.x - nx * push * (1 - shareA),
							a.mover.z - nz * push * (1 - shareA)
						)
					end
					if not okA and shareA == 1 then
						tryMove(arena, b, b.mover.x + nx * push, b.mover.z + nz * push)
					end
					if not okB and shareA == 0 then
						tryMove(arena, a, a.mover.x - nx * push, a.mover.z - nz * push)
					end
				end
			end
		end
		if not any then
			break
		end
	end
	return fixed
end

return separation
