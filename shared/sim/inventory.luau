--!strict
-- Inventories, stacking, load and atomic transfers (B016, spec 3.3).
-- Every inventory belongs to one world; transfers between worlds are refused.

local tune = require("../core/tune")
local tuning = require("../data/tuning")
local items = require("../data/items")
local tagstore = require("../core/tagstore")

export type Stack = {
	def: string,
	qty: number,
	owner: string?,
	dur: number?,
	fresh: number?,
	rune: string?,
	stolen: boolean?,
	tg: { string }?,
}

export type Inventory = {
	world: string,
	holder: string,
	tallies: number,
	items: { Stack },
	capacity: number?, -- weight limit before overload rules
	maxStacks: number?,
}

local inventory = {}

local DUR = tune.number(tuning, "durability_max")
local LIGHT = tune.number(tuning, "load_light")
local HEAVY = tune.number(tuning, "load_heavy")
local MAXLOAD = tune.number(tuning, "load_max")

function inventory.def(id: string): items.Item?
	return items[id]
end

-- Capacity = max(20, 30 + 2 x K(STR)).
function inventory.capacity(kStr: number): number
	return math.max(
		tune.number(tuning, "carry_min"),
		tune.number(tuning, "carry_base") + tune.number(tuning, "carry_per_str") * kStr
	)
end

function inventory.new(world: string, holder: string, capacity: number?): Inventory
	return { world = world, holder = holder, tallies = 0, items = {}, capacity = capacity }
end

function inventory.newPile(world: string, holder: string): Inventory
	return {
		world = world,
		holder = holder,
		tallies = 0,
		items = {},
		maxStacks = tune.number(tuning, "pile_stacks"),
	}
end

local function copyStack(s: Stack, qty: number?): Stack
	local c = table.clone(s)
	c.qty = qty or s.qty
	c.tg = if s.tg then table.clone(s.tg) else nil
	return c
end
inventory.copyStack = copyStack

function inventory.canStack(a: Stack, b: Stack): boolean
	local d = items[a.def]
	return d ~= nil
		and d.stack > 1
		and a.def == b.def
		and a.owner == b.owner
		and a.dur == b.dur
		and a.fresh == b.fresh
		and a.rune == b.rune
		and (a.stolen == true) == (b.stolen == true)
		and tagstore.equal(a.tg, b.tg)
end

function inventory.weight(inv: Inventory): number
	local w = 0
	for _, s in inv.items do
		w += items[s.def].weight * s.qty
	end
	return w
end

-- Returns the band name, speed multiplier and whether sprinting is allowed.
function inventory.load(inv: Inventory): (string, number, boolean)
	local cap = inv.capacity
	if not cap then
		return "Light", 1, true
	end
	local f = inventory.weight(inv) / cap
	if f <= LIGHT + 1e-9 then
		return "Light", 1, true
	elseif f <= HEAVY + 1e-9 then
		return "Heavy", tune.number(tuning, "load_heavy_speed"), true
	end
	return "Overloaded", tune.number(tuning, "load_over_speed"), false
end

local function whole(n: number): boolean
	return type(n) == "number" and n >= 1 and n % 1 == 0 and n < 1e9
end

-- Adds all of `stack` or nothing.
function inventory.add(inv: Inventory, stack: Stack): (boolean, string?)
	local d = items[stack.def]
	if not d then
		return false, "Unknown item"
	end
	if not whole(stack.qty) then
		return false, "Invalid quantity"
	end
	local tg, err = tagstore.normalize(stack.tg)
	if err then
		return false, err
	end
	if inv.capacity and inventory.weight(inv) + d.weight * stack.qty > inv.capacity * MAXLOAD + 1e-9 then
		return false, "Too heavy to carry"
	end
	local proto = copyStack(stack)
	proto.tg = tg
	if d.durable and proto.dur == nil then
		proto.dur = DUR
	end
	local work: { Stack } = {}
	for i, s in inv.items do
		work[i] = copyStack(s)
	end
	local left = proto.qty
	for _, s in work do
		if left > 0 and s.qty < d.stack and inventory.canStack(s, proto) then
			local n = math.min(left, d.stack - s.qty)
			s.qty += n
			left -= n
		end
	end
	while left > 0 do
		local n = math.min(left, d.stack)
		table.insert(work, copyStack(proto, n))
		left -= n
	end
	if inv.maxStacks and #work > inv.maxStacks then
		return false, "No room"
	end
	inv.items = work
	return true, nil
end

function inventory.remove(inv: Inventory, index: number, qty: number): (Stack?, string?)
	local s = inv.items[index]
	if not s then
		return nil, "No such item"
	end
	if not whole(qty) or qty > s.qty then
		return nil, "Invalid quantity"
	end
	local out = copyStack(s, qty)
	s.qty -= qty
	if s.qty == 0 then
		table.remove(inv.items, index)
	end
	return out, nil
end

function inventory.transfer(from: Inventory, to: Inventory, index: number, qty: number): (boolean, string?)
	if from.world ~= to.world then
		return false, "Items cannot move between worlds"
	end
	if from == to then
		return false, "Same inventory"
	end
	local s = from.items[index]
	if not s then
		return false, "No such item"
	end
	if not whole(qty) or qty > s.qty then
		return false, "Invalid quantity"
	end
	local ok, err = inventory.add(to, copyStack(s, qty))
	if not ok then
		return false, err
	end
	inventory.remove(from, index, qty)
	return true, nil
end

-- Counts units. With `plainOnly`, units carrying instance tags are skipped.
function inventory.count(inv: Inventory, def: string, plainOnly: boolean?): number
	local n = 0
	for _, s in inv.items do
		if s.def == def and not (plainOnly and s.tg) then
			n += s.qty
		end
	end
	return n
end

function inventory.countTagged(invs: { [string]: Inventory }, tag: string): number
	local n = 0
	for _, inv in invs do
		for _, s in inv.items do
			if tagstore.has(s.tg, tag) then
				n += s.qty
			end
		end
	end
	return n
end

function inventory.unitValue(s: Stack): number
	local v = items[s.def].value
	if tagstore.has(s.tg, "trait.mana_dense") then
		v *= tune.number(tuning, "trait_value_multiplier")
	end
	return v
end

return inventory
