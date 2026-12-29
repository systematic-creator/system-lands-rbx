--!strict
-- Spawn biomes, cell biomes and seeded tree tags (B024, spec 3.3 and 3.13).

local rng = require("../core/rng")
local tags = require("../core/tags")
local tune = require("../core/tune")
local tuning = require("../data/tuning")
local biomes = require("../data/biomes")
local nodes = require("../data/nodes")

local placement = {}

local function n(k: string): number
	return tune.number(tuning, k)
end

function placement.cellBiome(cx: number, cz: number): string
	return biomes.cells[cx .. "_" .. cz] or biomes.default
end

function placement.canSpawn(def: { spawn_biomes: { string } }, biome: string): boolean
	return table.find(def.spawn_biomes, biome) ~= nil
end

function placement.isTree(defId: string): boolean
	local d = nodes[defId]
	return d ~= nil and table.find(d.tags, "feat.tree") ~= nil
end

-- Seeded age and trait of one tree. Independent of placement order, so regrowth keeps both.
function placement.treeTraits(seed: number, cx: number, cz: number, objId: string): (string, string?)
	local key = cx .. "_" .. cz
	if biomes.opening[key] then
		return "age.young", nil
	end
	local s = rng.newStream(seed, "tree:" .. key .. ":" .. objId)
	local a, b = rng.nextFloat(s), rng.nextFloat(s)
	local ancient = biomes.defs[placement.cellBiome(cx, cz)].ancient == true
	local nearGrove = math.max(math.abs(cx - biomes.grove[1]), math.abs(cz - biomes.grove[2])) <= 1
	local age = "age.young"
	if ancient then
		if a < n("tree_ancient_chance") then
			age = "age.ancient"
		end
	elseif a < n(if nearGrove then "tree_old_chance_grove" else "tree_old_chance") then
		age = "age.old"
	end
	local dense = b < n(if ancient then "tree_dense_chance_ancient" else "tree_dense_chance")
	return age, if dense then "trait.mana_dense" else nil
end

function placement.charges(defId: string, age: string?): number
	if age == "age.ancient" then
		return 0
	elseif age == "age.old" then
		return n("tree_old_charges")
	end
	return nodes[defId].charges
end

-- Effective tags of a placed object: its type tags, its seeded tags and the biome it stands in.
function placement.effective(defId: string, biome: string, age: string?, trait: string?): tags.TagSet
	local inst = {}
	if age then
		table.insert(inst, age)
	end
	if trait then
		table.insert(inst, trait)
	end
	return tags.resolve({ typeTags = nodes[defId].tags, instance = inst, derivedInstance = { biome } })
end

return placement
