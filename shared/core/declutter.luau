--!strict
-- Screen-space declutter for overhead labels (playtest fixes, 12/29).
-- Boxes are in pixels: x, y is the center. Labels that overlap a higher-ranked
-- label are pushed straight up until they no longer overlap. Pure math, so it is testable.

export type Box = {
	id: string,
	x: number,
	y: number,
	w: number,
	h: number,
	rank: number, -- higher stays put; lower moves up
}

local declutter = {}

local function overlaps(a: Box, ay: number, b: Box, by: number, gap: number): boolean
	local dx = math.abs(a.x - b.x)
	local dy = math.abs((a.y + ay) - (b.y + by))
	return dx < (a.w + b.w) / 2 + gap and dy < (a.h + b.h) / 2 + gap
end

-- Returns id -> vertical shift in pixels (<= 0, negative is up).
function declutter.stack(boxes: { Box }, gap: number?): { [string]: number }
	local g = gap or 2
	local order = table.clone(boxes)
	table.sort(order, function(a, b)
		if a.rank ~= b.rank then
			return a.rank > b.rank
		end
		if a.y ~= b.y then
			return a.y > b.y -- lower on screen first keeps its place
		end
		return a.id < b.id
	end)
	local shift: { [string]: number } = {}
	local placed: { Box } = {}
	for _, box in order do
		local s = 0
		local moved = true
		local guard = 0
		while moved and guard < 64 do
			moved = false
			guard += 1
			for _, p in placed do
				local ps = shift[p.id]
				if overlaps(box, s, p, ps, g) then
					-- Put this box's bottom just above the placed box's top.
					s = (p.y + ps - p.h / 2 - g) - (box.y + box.h / 2)
					moved = true
				end
			end
		end
		shift[box.id] = s
		table.insert(placed, box)
	end
	return shift
end

-- True when no two boxes overlap after applying the shifts.
function declutter.clear(boxes: { Box }, shift: { [string]: number }, gap: number?): boolean
	local g = gap or 2
	for i = 1, #boxes do
		for j = i + 1, #boxes do
			local a, b = boxes[i], boxes[j]
			if overlaps(a, shift[a.id] or 0, b, shift[b.id] or 0, g) then
				return false
			end
		end
	end
	return true
end

return declutter
