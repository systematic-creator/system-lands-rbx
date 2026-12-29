--!strict
-- Tally ledger (B016, spec 3.14). Tallies are whole and non-negative. Every creation and removal is
-- recorded, and a transaction ID is applied at most once.

local tune = require("../core/tune")
local tuning = require("../data/tuning")
local inventory = require("./inventory")

export type Ledger = {
	world: string,
	created: { [string]: number },
	removed: { [string]: number },
	tx: { string },
}

local ledger = {}
local KEEP = tune.number(tuning, "ledger_tx_keep")

function ledger.new(world: string): Ledger
	return { world = world, created = {}, removed = {}, tx = {} }
end

local function check(l: Ledger, inv: inventory.Inventory, amount: number, tx: string?): string?
	if inv.world ~= l.world then
		return "Tallies cannot move between worlds"
	end
	if type(amount) ~= "number" or amount < 1 or amount % 1 ~= 0 or amount > 1e9 then
		return "Invalid amount"
	end
	if tx and table.find(l.tx, tx) then
		return "Already applied"
	end
	return nil
end

local function mark(l: Ledger, tx: string?)
	if tx then
		table.insert(l.tx, tx)
		if #l.tx > KEEP then
			table.remove(l.tx, 1)
		end
	end
end

function ledger.create(
	l: Ledger,
	inv: inventory.Inventory,
	amount: number,
	source: string,
	tx: string?
): (boolean, string?)
	local err = check(l, inv, amount, tx)
	if err then
		return false, err
	end
	inv.tallies += amount
	l.created[source] = (l.created[source] or 0) + amount
	mark(l, tx)
	return true, nil
end

function ledger.sink(
	l: Ledger,
	inv: inventory.Inventory,
	amount: number,
	sink: string,
	tx: string?
): (boolean, string?)
	local err = check(l, inv, amount, tx)
	if err then
		return false, err
	end
	if inv.tallies < amount then
		return false, "Not enough tallies"
	end
	inv.tallies -= amount
	l.removed[sink] = (l.removed[sink] or 0) + amount
	mark(l, tx)
	return true, nil
end

function ledger.pay(
	l: Ledger,
	from: inventory.Inventory,
	to: inventory.Inventory,
	amount: number,
	tx: string?
): (boolean, string?)
	local err = check(l, from, amount, tx) or check(l, to, amount, tx)
	if err then
		return false, err
	end
	if from == to then
		return false, "Same purse"
	end
	if from.tallies < amount then
		return false, "Not enough tallies"
	end
	from.tallies -= amount
	to.tallies += amount
	mark(l, tx)
	return true, nil
end

-- Service fee: half, rounded up, leaves the economy; the rest goes to the provider.
function ledger.service(
	l: Ledger,
	from: inventory.Inventory,
	to: inventory.Inventory,
	fee: number,
	tx: string?
): (boolean, string?)
	local err = check(l, from, fee, tx) or check(l, to, fee, tx)
	if err then
		return false, err
	end
	if from.tallies < fee then
		return false, "Not enough tallies"
	end
	local sunk = math.ceil(fee / 2)
	ledger.sink(l, from, sunk, "service")
	if fee > sunk then
		ledger.pay(l, from, to, fee - sunk)
	end
	mark(l, tx)
	return true, nil
end

local function sum(t: { [string]: number }): number
	local n = 0
	for _, v in t do
		n += v
	end
	return n
end

-- True when the tallies held equal everything created minus everything removed.
function ledger.balanced(l: Ledger, invs: { [string]: inventory.Inventory }): boolean
	local held = 0
	for _, inv in invs do
		held += inv.tallies
	end
	return held == sum(l.created) - sum(l.removed)
end

return ledger
