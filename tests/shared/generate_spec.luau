--!strict
local t = require("./harness")
local serialize = require("../../shared/save/serialize")
local codec = require("../../shared/save/codec")
local generate = require("../../shared/sim/people/generate")
local names = require("../../shared/data/names")

t.test("households are independent of order and survive reload and member removal", function()
	local p = serialize.blank(71)
	local q = serialize.blank(71)
	generate.household(q, "other")
	local first = generate.household(p, "one")
	t.eq(codec.encode(first), codec.encode(generate.household(q, "one")))
	p = codec.decode(codec.encode(p))
	t.eq(codec.encode(first), codec.encode(generate.household(p, "one")))
	table.remove(p.households.one.members, 1)
	for id, r in generate.household(p, "one") do
		t.eq(r.name, first[id].name)
	end
end)

t.test("all sizes, unique household names, distinct traits and approved backgrounds", function()
	local sizes = {}
	local paths = { "bushcraft", "fieldkeeper", "builder", "herbal", "trailwise", "trader" }
	local p = serialize.blank(10)
	for i = 1, 100 do
		local key = "h" .. i
		local seen = {}
		for _, r in generate.household(p, key) do
			t.ok(not seen[r.name] and not names.reserved[r.name])
			seen[r.name] = true
			t.eq(#r.traits, 2)
			t.ok(r.traits[1] ~= r.traits[2])
			t.ok(table.find(paths, string.match(r.background, "^path%.(%w+)%.basic$")) ~= nil)
		end
		local n = #p.households[key].members
		t.ok(n >= 1 and n <= 6)
		sizes[n] = true
	end
	for n = 1, 6 do
		t.ok(sizes[n])
	end
end)
t.finish("generate_spec")
