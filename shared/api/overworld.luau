--!strict
-- Connects the generated world, pathing, discovery and deltas to a play state (B029).

local tune = require("../core/tune")
local tuning = require("../data/tuning")
local biomes = require("../data/biomes")
local nodes = require("../data/nodes")
local testCell = require("../data/cells/test_interior")
local world = require("../sim/world")
local worldgen = require("../sim/worldgen")
local placement = require("../sim/placement")
local pathqueue = require("../sim/pathqueue")
local discovery = require("../sim/discovery")
local deltas = require("../sim/deltas")
local movement = require("../sim/movement")
local party = require("../sim/party")
local inventory = require("../sim/inventory")
local serialize = require("../save/serialize")
local codec = require("../save/codec")

local overworld = {}

local RANGE = tune.number(tuning, "interact_range")
local SPLIT = tune.number(tuning, "party_split_cells")
local AGE = { ["age.young"] = "Young", ["age.old"] = "Old", ["age.ancient"] = "Ancient" }

function overworld.new(play: any, seed: number, custom: any?): any
	local w = custom or worldgen.newWorld(seed)
	local terrain = world.terrain(w)
	local q = pathqueue.new(terrain)
	local st = play.new(terrain, pathqueue.immediate(q))
	st.extra.overworld = { world = w, queue = q, map = {}, deltas = {}, changed = {} }
	return st
end

function overworld.start(): (number, number)
	return testCell.cell[1] * 32 + testCell.start[1], testCell.cell[2] * 32 + testCell.start[2]
end

local function leader(st: any): any
	return if st.party.controlled then st.party.byId[st.party.controlled] else st.party.members[1]
end

function overworld.anchors(st: any): { { number } }
	local list, seen = {}, {}
	for _, m in st.party.members do
		local cx, cz = world.cellOf(m.mover.x, m.mover.z)
		local k = world.key(cx, cz)
		if not seen[k] then
			seen[k] = true
			table.insert(list, { cx, cz })
		end
	end
	return list
end

function overworld.describe(st: any, key: string, o: any): string
	local ow = st.extra.overworld
	local def = nodes[o.def]
	local name = def.name
	if o.age and deltas.known(ow.deltas, key, o.id) then
		name = AGE[o.age] .. " " .. string.lower(name) .. (if o.trait then " (mana-dense)" else "")
	end
	if o.age == "age.ancient" and deltas.known(ow.deltas, key, o.id) then
		return name
	end
	return string.format("%s: %d left", name, deltas.charges(ow.deltas, key, o, st.clock.elapsed))
end

-- Nearest thing the member can interact with.
function overworld.nearest(st: any, x: number, z: number): (any, any, string?)
	local ow = st.extra.overworld
	local cx, cz = world.cellOf(x, z)
	local best: any, bestCell: any, kind: string?, bestD = nil, nil, nil, RANGE
	for a = cx - 1, cx + 1 do
		for b = cz - 1, cz + 1 do
			local c = world.cell(ow.world, a, b)
			if c then
				for _, o in c.objects do
					local d = movement.distance(x, z, o.x + 0.5, o.z + 0.5)
					if d <= bestD and not deltas.isRemoved(ow.deltas, c.key, o.id) then
						best, bestCell, kind, bestD = o, c, "node", d
					end
				end
				for _, l in c.lookouts do
					local d = movement.distance(x, z, l.x + 0.5, l.z + 0.5)
					if d <= bestD then
						best, bestCell, kind, bestD = l, c, "lookout", d
					end
				end
			end
		end
	end
	return best, bestCell, kind
end

local function interact(st: any, m: any, out: { any }): (boolean, string?)
	local ow = st.extra.overworld
	local o, c, kind = overworld.nearest(st, m.mover.x, m.mover.z)
	if not o then
		return false, "Nothing nearby"
	end
	local function say(text: string)
		table.insert(out, { type = "Notice", text = text })
	end
	if kind == "lookout" then
		local n = discovery.lookout(ow.map, c.cx, c.cz, ow.world.width, ow.world.height)
		say(string.format("From the lookout you see %d new areas", n))
		if ow.onLookout then
			ow.onLookout(o.id)
		end
		return true, nil
	end
	deltas.reveal(ow.deltas, c.key, o)
	local def = nodes[o.def]
	local have = deltas.charges(ow.deltas, c.key, o, st.clock.elapsed)
	if have <= 0 or def.id == "node.fishing_spot" then
		say(
			overworld.describe(st, c.key, o)
				.. (if def.id == "node.fishing_spot" then " (needs a rod)" else "")
		)
		return true, nil
	end
	-- Test stand-in until gathering arrives in M2: one press harvests the whole node.
	local w = st.extra.world
	local inv = w.inventories[m.id]
	local prior = deltas.peek(ow.deltas, c.key, o.id)
	local traitNext = o.trait ~= nil and not (prior and prior.took and have < placement.charges(o.def, o.age))
	local trial = inventory.new(inv.world, inv.holder, inv.capacity)
	for i, s in inv.items do
		trial.items[i] = inventory.copyStack(s)
	end
	local dense = traitNext
		and inventory.countTagged(w.inventories, o.trait) < tune.number(tuning, "trait_world_cap")
	local ok, why = true, nil :: string?
	if dense then
		ok, why = inventory.add(trial, { def = def.item, qty = 1, tg = { o.trait } })
	end
	local plain = have - (if dense then 1 else 0)
	if ok and plain > 0 then
		ok, why = inventory.add(trial, { def = def.item, qty = plain })
	end
	if not ok then
		return false, why
	end
	inv.items = trial.items
	deltas.harvest(ow.deltas, c.key, o, have, st.clock.elapsed)
	serialize.applyLoad(st)
	st.extra.goodsDirty = true
	table.insert(ow.changed, { key = c.key, id = o.id })
	say("Harvested. " .. overworld.describe(st, c.key, o))
	if ow.onGather then
		ow.onGather(m.id, def.item, have, c.key)
	end
	return true, nil
end

-- Call after serialize.attach or serialize.read.
function overworld.install(st: any)
	local ow = st.extra.overworld
	local w = st.extra.world
	local region = w.base.regions.valewood
	ow.map = codec.copy(region.discovery)
	ow.deltas = codec.copy(region.cells)
	table.insert(w.writers, function(p: any)
		p.regions.valewood.discovery = codec.copy(ow.map)
		p.regions.valewood.cells = codec.copy(ow.deltas)
	end)
	-- Saves from the S2 test area may hold positions outside walkable ground.
	local sx, sz = overworld.start()
	if ow.startX then
		sx, sz = ow.startX, ow.startZ
	end
	for _, m in st.party.members do
		if not movement.walkable(st.party.terrain, m.mover.x, m.mover.z) then
			m.mover.x, m.mover.z = sx, sz
		end
		discovery.enter(ow.map, m.mover.x, m.mover.z)
	end
	st.party.checkMove = function(x: number, z: number): string?
		local l = st.party.members[1]
		local ax, az = world.cellOf(l.mover.x, l.mover.z)
		local bx, bz = world.cellOf(x, z)
		return if world.cellDistance(ax, az, bx, bz) > SPLIT
			then "Too far from the leader. Regroup first."
			else nil
	end
	st.commands.Interact = function(_cmd: any, out: { any })
		if st.clock.speed == 0 then
			return false, "Resume time first"
		end
		local ok: boolean, why: any = interact(st, leader(st), out)
		return ok, why
	end
	local prompt: string? = nil
	local counter = 0
	table.insert(st.hooks, function()
		pathqueue.step(ow.queue)
		for _, m in st.party.members do
			discovery.enter(ow.map, m.mover.x, m.mover.z)
		end
		counter += 1
		if counter % 3 == 1 then
			local l = leader(st)
			local o, c, kind = overworld.nearest(st, l.mover.x, l.mover.z)
			prompt = if kind == "lookout"
				then "Lookout"
				elseif o then overworld.describe(st, c.key, o)
				else nil
		end
	end)
	st.snapshotParts.world = function()
		local l = leader(st)
		local cx, cz = world.cellOf(l.mover.x, l.mover.z)
		local c = world.cell(ow.world, cx, cz) :: world.Cell
		local inside = false
		for _, r in c.roofs do
			if l.mover.x >= r.x0 and l.mover.x < r.x1 + 1 and l.mover.z >= r.z0 and l.mover.z < r.z1 + 1 then
				inside = true
			end
		end
		return {
			cell = c.key,
			biome = biomes.defs[c.biome].name,
			explored = discovery.count(ow.map, discovery.EXPLORED),
			seen = discovery.count(ow.map, discovery.SEEN),
			inside = inside,
			prompt = prompt,
		}
	end
end

function overworld.populate(st: any)
	local x, z = overworld.start()
	party.add(st.party, "m1", "Leader", x, z)
	party.add(st.party, "m2", "Ally 1", x - 1.5, z)
	party.add(st.party, "m3", "Ally 2", x - 1.5, z + 1)
	party.control(st.party, "m1")
end

function overworld.isDepleted(st: any, key: string, o: any): boolean
	return o.age ~= "age.ancient" and deltas.charges(st.extra.overworld.deltas, key, o, st.clock.elapsed) <= 0
end

return overworld
