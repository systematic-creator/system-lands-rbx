--!strict
-- Grid A* (B025, spec 3.3): eight directions, no corner cutting, terrain costs.

local tune = require("../core/tune")
local tuning = require("../data/tuning")
local movement = require("./movement")

local pathing = {}

local MAX_NODES = tune.number(tuning, "path_max_nodes")
local SQRT2 = math.sqrt(2)
local DIRS = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 }, { 1, 1 }, { 1, -1 }, { -1, 1 }, { -1, -1 } }

local function key(x: number, z: number): number
	return (x + 4096) * 8192 + (z + 4096)
end

local function heur(ax: number, az: number, bx: number, bz: number): number
	local dx, dz = math.abs(ax - bx), math.abs(az - bz)
	return math.max(dx, dz) + (SQRT2 - 1) * math.min(dx, dz)
end

-- Drops waypoints that a straight walk can skip without leaving cheaper terrain.
local function smooth(
	terrain: movement.Terrain,
	sx: number,
	sz: number,
	pts: { movement.Point }
): { movement.Point }
	local out = {}
	local cx, cz = sx, sz
	local i = 1
	while i <= #pts do
		local j = i
		local cost = movement.cost(terrain(math.floor(pts[i].x), math.floor(pts[i].z)))
		while j < #pts and j - i < 12 do
			local nx = pts[j + 1]
			if movement.cost(terrain(math.floor(nx.x), math.floor(nx.z))) ~= cost then
				break
			end
			if not movement.lineClear(terrain, cx, cz, nx.x, nx.z) then
				break
			end
			j += 1
		end
		table.insert(out, pts[j])
		cx, cz = pts[j].x, pts[j].z
		i = j + 1
	end
	return out
end

-- Returns waypoints and the number of nodes expanded.
function pathing.find(
	terrain: movement.Terrain,
	ax: number,
	az: number,
	bx: number,
	bz: number,
	limit: number?
): ({ movement.Point }?, number)
	local sx, sz, gx, gz = math.floor(ax), math.floor(az), math.floor(bx), math.floor(bz)
	if not movement.isTraversable(terrain(gx, gz)) then
		return nil, 0
	end
	if sx == gx and sz == gz then
		return { { x = bx, z = bz } }, 0
	end
	local cache: { [number]: number } = {}
	local function cost(x: number, z: number): number
		local k = key(x, z)
		local c = cache[k]
		if not c then
			c = movement.cost(terrain(x, z))
			cache[k] = c
		end
		return c
	end

	-- Binary heap of (f, x, z).
	local hf, hx, hz = {}, {}, {}
	local size = 0
	local function swap(a: number, b: number)
		hf[a], hf[b] = hf[b], hf[a]
		hx[a], hx[b] = hx[b], hx[a]
		hz[a], hz[b] = hz[b], hz[a]
	end
	local function push(f: number, x: number, z: number)
		size += 1
		hf[size], hx[size], hz[size] = f, x, z
		local i = size
		while i > 1 do
			local p = i // 2
			if hf[p] <= hf[i] then
				break
			end
			swap(i, p)
			i = p
		end
	end
	local function pop(): (number, number)
		local x, z = hx[1], hz[1]
		hf[1], hx[1], hz[1] = hf[size], hx[size], hz[size]
		size -= 1
		local i = 1
		while true do
			local l, r, m = i * 2, i * 2 + 1, i
			if l <= size and hf[l] < hf[m] then
				m = l
			end
			if r <= size and hf[r] < hf[m] then
				m = r
			end
			if m == i then
				break
			end
			swap(i, m)
			i = m
		end
		return x, z
	end

	local start, goal = key(sx, sz), key(gx, gz)
	local g: { [number]: number } = { [start] = 0 }
	local from: { [number]: number } = {}
	local closed: { [number]: boolean } = {}
	push(heur(sx, sz, gx, gz), sx, sz)
	local expanded = 0
	local cap = limit or MAX_NODES
	while size > 0 do
		local x, z = pop()
		local k = key(x, z)
		if closed[k] then
			continue
		end
		if k == goal then
			local rev = {}
			local cur = k
			while cur ~= start do
				local px, pz = cur // 8192 - 4096, cur % 8192 - 4096
				table.insert(rev, { x = px + 0.5, z = pz + 0.5 })
				cur = from[cur]
			end
			rev[1] = { x = bx, z = bz }
			local pts = {}
			for i = #rev, 1, -1 do
				table.insert(pts, rev[i])
			end
			return smooth(terrain, ax, az, pts), expanded
		end
		closed[k] = true
		expanded += 1
		if expanded > cap then
			return nil, expanded
		end
		for _, d in DIRS do
			local nx, nz = x + d[1], z + d[2]
			local c = cost(nx, nz)
			if c == math.huge then
				continue
			end
			local diag = d[1] ~= 0 and d[2] ~= 0
			if diag and (cost(nx, z) == math.huge or cost(x, nz) == math.huge) then
				continue
			end
			local nk = key(nx, nz)
			local ng = g[k] + c * (if diag then SQRT2 else 1)
			if not closed[nk] and (g[nk] == nil or ng < g[nk]) then
				g[nk] = ng
				from[nk] = k
				push(ng + heur(nx, nz, gx, gz), nx, nz)
			end
		end
	end
	return nil, expanded
end

return pathing
