--!strict
local t = require("./harness")
local tiers = require("../../shared/sim/tiers")

t.test("caps and priority", function()
	local list = {}
	for i = 1, 80 do
		table.insert(list, { id = "a" .. i, rank = 5, dist = i, cellDist = 1 })
	end
	table.insert(list, { id = "p", rank = 1, dist = 500, cellDist = 0, pinned = true })
	table.insert(list, { id = "e", rank = 2, dist = 400, cellDist = 1, pinned = true })
	table.insert(list, { id = "far", rank = 2, dist = 1, cellDist = 3 })
	local out = tiers.assign(list :: any)
	local c: { [string]: number } = {}
	for _, v in out do
		c[v] = (c[v] or 0) + 1
	end
	t.eq(c.full, 24)
	t.eq(c.reduced, 24)
	t.eq(out.p, "full")
	t.eq(out.e, "full")
	t.eq(out.far, "abstract")
end)
t.test("update rates", function()
	local a, b = 0, 0
	for i = 1, 10 do
		a += if tiers.due("full", i, 0, false) then 1 else 0
		b += if tiers.due("reduced", i, 0, false) then 1 else 0
	end
	t.eq(a, 5)
	t.eq(b, 2)
	t.ok(not tiers.due("abstract", 0, 0, true))
end)
t.finish("tiers_spec")
