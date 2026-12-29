--!strict
-- Per-member order queue (B009, spec 3.8). Up to 4 orders, counting the one in progress.

local tune = require("../core/tune")
local tuning = require("../data/tuning")

export type Order = {
	kind: string,
	x: number?,
	z: number?,
	target: string?,
	started: boolean,
	grouped: boolean?,
}

export type Queue = { items: { Order } }

local orders = {}

orders.MAX = tune.number(tuning, "order_queue_max")
orders.KINDS = table.freeze({
	"Move",
	"Attack",
	"Follow",
	"Hold",
	"Interact",
	"Revive",
	"Skill",
	"Retreat",
	"Sneak",
	"Distract",
	"KnockOut",
	"Ambush",
	"PickUp",
	"SetDown",
})

function orders.new(): Queue
	return { items = {} }
end

function orders.isKind(kind: string): boolean
	return table.find(orders.KINDS, kind) ~= nil
end

function orders.count(q: Queue): number
	return #q.items
end

function orders.current(q: Queue): Order?
	return q.items[1]
end

function orders.push(q: Queue, order: Order): (boolean, string?)
	if not orders.isKind(order.kind) then
		return false, "Unknown order"
	end
	if #q.items >= orders.MAX then
		return false, string.format("Queue is full (%d orders)", orders.MAX)
	end
	table.insert(q.items, order)
	return true, nil
end

function orders.replace(q: Queue, order: Order): (boolean, string?)
	if not orders.isKind(order.kind) then
		return false, "Unknown order"
	end
	q.items = { order }
	return true, nil
end

-- Removes the most recently added order.
function orders.undo(q: Queue): Order?
	return table.remove(q.items)
end

function orders.finish(q: Queue): Order?
	return table.remove(q.items, 1)
end

function orders.clear(q: Queue)
	q.items = {}
end

-- When the player takes direct control, an order already under way ends and unstarted ones are kept.
function orders.suspend(q: Queue)
	local first = q.items[1]
	if first and first.started then
		table.remove(q.items, 1)
	end
end

return orders
