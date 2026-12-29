--!strict
-- Converts between live play state and a v1 save payload (B017, spec 5.3).
-- Collections this build does not simulate yet are carried through unchanged.

local rng = require("../core/rng")
local schema = require("../schema/save")
local codec = require("./codec")
local clock = require("../sim/time")
local party = require("../sim/party")
local orders = require("../sim/orders")
local inventory = require("../sim/inventory")
local ledger = require("../sim/ledger")

export type WorldState = {
	id: string,
	seed: number,
	nextId: number,
	streams: { [string]: rng.Stream },
	inventories: { [string]: inventory.Inventory },
	ledger: ledger.Ledger,
	base: any, -- the payload as loaded, for fields owned by later systems
	writers: { (payload: any) -> () },
}

local serialize = {}

function serialize.defaultSettings(seed: number): any
	return {
		version = 1,
		preset = "Standard",
		rules = {
			["rule.growth"] = 1,
			["rule.gather"] = 1,
			["rule.damage_taken"] = 1,
			["rule.injury"] = "Standard",
			["rule.hunger"] = 1,
			["rule.storyteller"] = "Standard",
			["rule.player_aging"] = true,
			["rule.creature_density"] = 1,
		},
		structure = {
			["setup.seed"] = seed,
			["setup.population"] = 1,
			["setup.region_count"] = 1,
			["setup.start_region"] = "region.valewood",
		},
	}
end

function serialize.blank(seed: number): any
	local p: any = {}
	for _, k in schema.COLLECTIONS do
		p[k] = {}
	end
	p.header = { seed = seed, sim_seconds = 0, next_id = 1, settings = serialize.defaultSettings(seed) }
	p.rng = rng.snapshot(rng.newStreams(seed))
	p.player = { leadership_granted = false, guidance = true, lessons = {}, flags = {} }
	p.regions = { valewood = { discovery = {}, cells = {}, weather = {}, habitats = {} } }
	p.party = { members = {}, reserve = {}, orders = {} }
	p.economy = { ledger = { created = {}, removed = {} }, tx = {} }
	return p
end

function serialize.baseStats(): { [string]: number }
	local s = {}
	for _, k in schema.STATS do
		s[k] = 5
	end
	return s
end

-- Attaches fresh world state to a play state that already has its party.
function serialize.attach(st: any, worldId: string, seed: number): WorldState
	local w: WorldState = {
		id = worldId,
		seed = seed,
		nextId = 1,
		streams = rng.newStreams(seed),
		inventories = {},
		ledger = ledger.new(worldId),
		base = serialize.blank(seed),
		writers = {},
	}
	for _, m in st.party.members do
		w.inventories[m.id] = inventory.new(worldId, m.id, inventory.capacity(0))
	end
	st.extra.world = w
	return w
end

-- Starting kit (spec 2.4).
function serialize.giveStartingKit(w: WorldState, id: string)
	local inv = w.inventories[id]
	ledger.create(w.ledger, inv, 10, "start")
	inventory.add(inv, { def = "item.berries", qty = 6 })
	inventory.add(inv, { def = "item.bandage", qty = 1 })
	inventory.add(inv, { def = "item.fiber_wrap", qty = 1 })
end

function serialize.applyLoad(st: any)
	local w: WorldState = st.extra.world
	for _, m in st.party.members do
		local inv = w.inventories[m.id]
		if inv then
			local _, mult, sprint = inventory.load(inv)
			m.mover.loadMult = mult
			m.mover.canSprint = sprint
		end
	end
end

local function r2(n: number): number
	return math.floor(n * 100 + 0.5) / 100
end

function serialize.cellKey(x: number, z: number): string
	return string.format("%d_%d", math.floor(x / 32), math.floor(z / 32))
end

function serialize.write(st: any): any
	local w: WorldState = st.extra.world
	local p = codec.copy(w.base)
	p.header.seed = w.seed
	p.header.sim_seconds = r2(st.clock.elapsed)
	p.header.next_id = w.nextId
	p.rng = rng.snapshot(w.streams)
	p.player.controlled_id = st.party.controlled
	local members, queues = {}, {}
	for i, m in st.party.members do
		local c = p.characters[m.id]
			or { kind = if i == 1 then "player" else "npc", stats = serialize.baseStats() }
		c.name = m.name
		c.pos = { r2(m.mover.x), r2(m.mover.z) }
		c.cell = serialize.cellKey(m.mover.x, m.mover.z)
		c.state = if m.holding then "hold" else nil
		p.characters[m.id] = c
		table.insert(members, m.id)
		if #m.queue.items > 0 then
			local q = {}
			for _, o in m.queue.items do
				table.insert(q, { kind = o.kind, x = o.x, z = o.z, target = o.target, grouped = o.grouped })
			end
			queues[m.id] = q
		end
	end
	p.party.members = members
	p.party.orders = queues
	local invs = {}
	for id, inv in w.inventories do
		local list = {}
		for i, s in inv.items do
			list[i] = inventory.copyStack(s)
		end
		invs[id] = { holder = inv.holder, tallies = inv.tallies, items = list }
	end
	p.inventories = invs
	p.economy.ledger = { created = table.clone(w.ledger.created), removed = table.clone(w.ledger.removed) }
	p.economy.tx = table.clone(w.ledger.tx)
	for _, fn in w.writers do
		fn(p)
	end
	if p.stealth and next(p.stealth) == nil then
		p.stealth = nil
	end
	return p
end

-- Loads a validated payload into an empty play state. Time does not advance for the time spent away.
function serialize.read(st: any, worldId: string, payload: any): WorldState
	local p = codec.copy(payload)
	for _, c in p.characters do
		-- Records written before D62 load PERCEPTION at 5.
		if c.stats and c.stats.PERCEPTION == nil then
			c.stats.PERCEPTION = 5
		end
	end
	local w: WorldState = {
		id = worldId,
		seed = p.header.seed,
		nextId = p.header.next_id,
		streams = rng.restore(p.rng),
		inventories = {},
		ledger = {
			world = worldId,
			created = codec.copy(p.economy.ledger.created),
			removed = codec.copy(p.economy.ledger.removed),
			tx = codec.copy(p.economy.tx),
		},
		base = p,
		writers = {},
	}
	st.clock = clock.new(p.header.sim_seconds)
	for _, id in p.party.members do
		local c = p.characters[id]
		local m = party.add(st.party, id, c.name or id, c.pos[1], c.pos[2])
		m.holding = c.state == "hold"
		for _, o in p.party.orders[id] or {} do
			orders.push(
				m.queue,
				{ kind = o.kind, x = o.x, z = o.z, target = o.target, grouped = o.grouped, started = false }
			)
		end
	end
	party.control(st.party, p.player.controlled_id)
	for id, rec in p.inventories do
		local inv =
			inventory.new(worldId, rec.holder, if st.party.byId[id] then inventory.capacity(0) else nil)
		inv.tallies = rec.tallies
		for i, s in rec.items do
			inv.items[i] = inventory.copyStack(s)
		end
		w.inventories[id] = inv
	end
	st.extra.world = w
	serialize.applyLoad(st)
	return w
end

return serialize
