--!strict
-- Encounter lifecycle: budgets, start, victory and wipes (B032, spec 3.10).

local tune = require("../../core/tune")
local tuning = require("../../data/tuning")
local creatures = require("../../data/creatures")
local stats = require("../../system/stats")
local rng = require("../../core/rng")
local movement = require("../movement")
local inventory = require("../inventory")
local sight = require("../stealth/sight")
local notice = require("../stealth/notice")
local enemy = require("../ai/enemy")
local actions = require("./actions")
local status = require("./status")

local encounter = {}
local function n(k: string): number
	return tune.number(tuning, k)
end

function encounter.new(
	terrain: movement.Terrain,
	pather: movement.Pather,
	field: sight.Field,
	stream: rng.Stream
): any
	return {
		terrain = terrain,
		pather = pather,
		field = field,
		rng = stream,
		list = {},
		byId = {},
		out = {},
		active = false,
		taken = 1,
		tick = 0,
		onAttacked = enemy.onAttacked,
	}
end

function encounter.add(arena: any, f: any)
	table.insert(arena.list, f)
	arena.byId[f.id] = f
end

function encounter.remove(arena: any, id: string)
	local f = arena.byId[id]
	if f then
		table.remove(arena.list, table.find(arena.list, f))
		arena.byId[id] = nil
	end
end

function encounter.budget(people: number, guardFighter: boolean?): number
	return math.clamp(people, 1, 3) + 1 + (if guardFighter then 0.5 else 0)
end

-- Picks foes in order while they fit the budget.
function encounter.choose(candidates: { string }, budget: number): { string }
	local out = {}
	for _, id in candidates do
		local cost = creatures.foes[id].budget
		if cost and cost <= budget and #out < n("enemy_max_active") then
			table.insert(out, id)
			budget -= cost
		end
	end
	return out
end

function encounter.foe(id: string, defId: string, x: number, z: number, opts: any?): any
	local def = creatures.foes[defId]
	local o = opts or {}
	local b = stats.base()
	b.REFLEX, b.CON, b.PERCEPTION = def.ref, def.con, def.per
	local weapon = if o.bow and def.bow then def.bow else def.light or creatures.weapons.unarmed
	local f = actions.fighter(id, "foe", movement.new(x, z), b, weapon)
	local mod = o.moderate == true
	f.def = defId
	f.name = def.name
	f.shape = def.shape
	f.maxHp = stats.round(def.hp * (if mod then 1.2 else 1))
	f.hp = f.maxHp
	f.armor = def.armor
	f.person = def.person == true
	f.hearing = def.hearing or 1
	f.group = o.group
	f.hostile = def.hostile
	f.protected = def.protected
	f.style = def.style
	f.heavy = if o.bow then nil else def.heavy
	f.heavyCd = if f.heavy then 2 else 0
	if mod then
		f.weapon = table.clone(f.weapon)
		f.weapon.base *= 1.1
		if f.heavy then
			f.heavy = table.clone(f.heavy)
			f.heavy.base *= 1.1
		end
	end
	f.perception = stats.perception(b, 1, not f.person)
	f.factor = sight.factor(f.perception)
	f.meter = notice.new()
	f.homeX, f.homeZ = x, z
	f.mover.agiMult = stats.moveMult(b)
	return f
end

-- Equips the best carried weapon and armor.
function encounter.equip(f: any, inv: inventory.Inventory)
	local best, armor, shield = creatures.weapons.unarmed, 0, false
	local worn: { [string]: boolean } = {}
	for _, s in inv.items do
		local w = creatures.weapons[s.def]
		if w and w.base > best.base then
			best = w
		end
		local a = creatures.armor[s.def]
		if a and not worn[s.def] then
			worn[s.def] = true
			armor += a
			shield = shield or s.def == "item.wooden_shield"
		end
	end
	local arrows = inventory.count(inv, "item.arrow")
	if best.ranged and arrows == 0 then
		best = creatures.weapons.unarmed
	end
	if best.ranged and shield then
		armor -= creatures.armor["item.wooden_shield"]
		shield = false
	end
	f.weapon, f.armor, f.shield = best, math.min(armor, n("armor_max")), shield
	f.arrows = arrows
end

-- Advances detection and actions and updates whether a fight is on.
function encounter.step(arena: any, dt: number)
	arena.tick += 1
	-- Detection at 5 Hz, staggered, at most 4 observers per step (spec 3.22).
	local budget = 4
	if arena.detect then
		arena.detect(arena, dt)
		budget = 0
	end
	for i, f in arena.list do
		if arena.detect then
			break
		end
		if f.side == "foe" and f.hostile and f.state == "up" and (f.tier or "full") == "full" then
			f.sense = (f.sense or 0) + dt
			if budget > 0 and (arena.tick + i) % 2 == 0 then
				budget -= 1
				enemy.perceive(arena, f, f.sense)
				f.sense = 0
			end
		end
	end
	for _, f in arena.list do
		actions.step(arena, f, dt)
	end
	for _, f in arena.list do
		if f.side == "foe" and f.hostile and (f.tier or "full") == "full" then
			enemy.step(arena, f, dt)
		end
	end
end

local function finish(arena: any)
	arena.active = false
	for _, f in arena.list do
		status.clear(f.status)
		f.mover.woundMult = 1
		f.blocking = false
		f.helping = nil
		f.act = nil
		f.lastHitBy = nil
		f.held = nil
	end
end

-- Returns "start", "end", "wipe" or nil.
function encounter.update(arena: any): string?
	local up, total, beaten = 0, 0, 0
	for _, f in arena.list do
		if f.side == "party" then
			total += 1
			if f.state == "up" then
				up += 1
			end
		elseif f.state ~= "up" then
			beaten += 1
		end
	end
	local fighting = enemy.engagedCount(arena) > 0
	if total > 0 and up == 0 then
		finish(arena)
		for _, f in arena.list do
			if f.side == "party" then
				actions.wake(f, n("wipe_hp"))
				f.fatigue = math.min(100, f.fatigue + n("wipe_fatigue"))
			elseif f.meter then
				f.meter = notice.new()
				f.mover.x, f.mover.z = f.homeX, f.homeZ
				movement.stop(f.mover)
				f.focus = nil
				f.cooldown = 0
			end
		end
		return "wipe"
	end
	if fighting and not arena.active then
		arena.active = true
		arena.beatenAtStart = beaten
		return "start"
	elseif not fighting and arena.active then
		finish(arena)
		for _, f in arena.list do
			if f.side == "party" and f.state == "down" then
				actions.wake(f, n("wake_hp"))
				f.wounded = beaten > (arena.beatenAtStart or 0)
			end
		end
		return "end"
	end
	return nil
end

-- Moves unequipped materials and trade goods into a recoverable pack.
function encounter.dropPack(from: inventory.Inventory, pack: inventory.Inventory)
	local keep = {}
	for _, s in from.items do
		local d = inventory.def(s.def) :: any
		local drop = table.find(d.tags, "use.raw")
			or table.find(d.tags, "use.part")
			or table.find(d.tags, "use.goods")
		if drop and inventory.add(pack, inventory.copyStack(s)) then
			continue
		end
		table.insert(keep, s)
	end
	from.items = keep
end

return encounter
