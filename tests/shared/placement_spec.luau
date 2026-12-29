--!strict
local t = require("./harness")
local f = require("./fixture")
local placement = require("../../shared/sim/placement")
local worldgen = require("../../shared/sim/worldgen")
local biomes = require("../../shared/data/biomes")
local nodes = require("../../shared/data/nodes")

t.test("all tags and spawn biomes are valid", function()
	for b, def in biomes.defs do
		t.ok(f.index.byId[b], b)
		for id in def.counts do
			t.ok(placement.canSpawn(nodes[id], b), id .. " in " .. b)
		end
	end
	for _, b in biomes.cells do
		t.ok(biomes.defs[b], b)
	end
	for _, d in nodes do
		for _, tag in d.tags do
			t.ok(f.index.byId[tag], tag)
		end
	end
end)

t.test("generated nodes respect spawn biomes", function()
	for _, c in { { 0, 3 }, { 9, 3 }, { 8, 1 }, { 12, 10 } } do
		local cell = worldgen.generate(3, c[1], c[2])
		t.ok(#cell.objects > 0, cell.key)
		for _, o in cell.objects do
			t.ok(placement.canSpawn(nodes[o.def], cell.biome))
		end
	end
end)

local function rates(cx: number, cz: number, age: string): (number, number)
	local a, d = 0, 0
	for i = 1, 4000 do
		local got, trait = placement.treeTraits(11, cx, cz, "g" .. i)
		if got == age then
			a += 1
		end
		if trait then
			d += 1
		end
	end
	return a / 4000, d / 4000
end

t.test("tree age and trait rates", function()
	local old, dense = rates(5, 9, "age.old")
	t.near(old, 0.2, 0.03)
	t.near(dense, 0.02, 0.01)
	t.near((rates(14, 3, "age.old")), 0.8, 0.03)
	local anc, d2 = rates(12, 10, "age.ancient")
	t.near(anc, 0.5, 0.03)
	t.near(d2, 0.15, 0.03)
	local young, d3 = rates(4, 6, "age.young")
	t.eq(young, 1)
	t.eq(d3, 0)
end)

t.test("effective tags use the cell biome", function()
	local set = placement.effective("node.tree", "biome.meadow", "age.old", nil)
	t.ok(set["biome.meadow"] and set["age.old"] and not set["biome.forest"])
	t.eq(placement.charges("node.tree", "age.old"), 8)
	t.eq(placement.charges("node.tree", "age.ancient"), 0)
end)

t.finish("placement_spec")
