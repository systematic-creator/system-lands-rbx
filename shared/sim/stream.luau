--!strict
-- Cell streaming lifecycle (B026, spec 5.2). Cells near any party anchor load; distant ones unload
-- after a margin so walking along a border does not thrash.

local tune = require("../core/tune")
local tuning = require("../data/tuning")
local world = require("./world")

export type Stream = {
	world: world.World,
	radius: number,
	margin: number,
	loaded: { [string]: boolean },
	pinned: { [string]: boolean },
}

local stream = {}

function stream.new(w: world.World, radius: number?, margin: number?): Stream
	return {
		world = w,
		radius = radius or tune.number(tuning, "stream_full_radius"),
		margin = margin or tune.number(tuning, "stream_unload_margin"),
		loaded = {},
		pinned = {},
	}
end

-- Simulation tier of a cell given anchor cells.
function stream.tier(cx: number, cz: number, anchors: { { number } }): string
	local d = math.huge
	for _, a in anchors do
		d = math.min(d, world.cellDistance(cx, cz, a[1], a[2]))
	end
	if d <= tune.number(tuning, "stream_full_radius") then
		return "full"
	elseif d <= tune.number(tuning, "stream_reduced_radius") then
		return "reduced"
	end
	return "abstract"
end

-- Returns cells to load (nearest first) and cells to unload.
function stream.update(s: Stream, anchors: { { number } }): ({ string }, { string })
	local want: { [string]: number } = {}
	for _, a in anchors do
		for dx = -s.radius, s.radius do
			for dz = -s.radius, s.radius do
				local cx, cz = a[1] + dx, a[2] + dz
				if world.inBounds(s.world, cx, cz) then
					local k = world.key(cx, cz)
					local d = math.abs(dx) + math.abs(dz)
					if not s.loaded[k] and (want[k] == nil or d < want[k]) then
						want[k] = d
					end
				end
			end
		end
	end
	local load = {}
	for k in want do
		table.insert(load, k)
		s.loaded[k] = true
	end
	table.sort(load, function(a, b)
		if want[a] ~= want[b] then
			return want[a] < want[b]
		end
		return a < b
	end)
	local drop = {}
	for k in s.loaded do
		if not s.pinned[k] then
			local cx, cz = world.parseKey(k)
			local near = false
			for _, a in anchors do
				if world.cellDistance(cx, cz, a[1], a[2]) <= s.radius + s.margin then
					near = true
					break
				end
			end
			if not near then
				table.insert(drop, k)
			end
		end
	end
	table.sort(drop)
	for _, k in drop do
		s.loaded[k] = nil
	end
	return load, drop
end

-- Frees cached cells that were generated outside the streamed set, for example by a
-- neighbour scan or a long path. Returns how many were freed.
function stream.trim(s: Stream, anchors: { { number } }): number
	local freed = 0
	local keep = s.radius + s.margin + 1
	for k, c in s.world.cells do
		if not s.loaded[k] then
			local near = false
			for _, a in anchors do
				if world.cellDistance(c.cx, c.cz, a[1], a[2]) <= keep then
					near = true
					break
				end
			end
			if not near then
				world.release(s.world, k)
				freed += 1
			end
		end
	end
	return freed
end

-- Puts the cells under the anchors first, so a teleport never leaves the party over nothing.
function stream.urgent(queue: { string }, anchors: { { number } }): { string }
	local now = {}
	for _, a in anchors do
		local k = world.key(a[1], a[2])
		local i = table.find(queue, k)
		if i then
			table.remove(queue, i)
			table.insert(now, k)
		end
	end
	return now
end

return stream
