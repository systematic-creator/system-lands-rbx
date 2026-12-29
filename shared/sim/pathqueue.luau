--!strict
-- Budgeted path requests (B025, spec 5.4). Requests are served in order within a per-step node budget.
-- Failed searches are remembered briefly so a stuck follower does not repeat them every step.

local tune = require("../core/tune")
local tuning = require("../data/tuning")
local movement = require("./movement")
local pathing = require("./pathing")

export type Request = { ax: number, az: number, bx: number, bz: number, done: ({ movement.Point }?) -> () }
export type Queue = {
	terrain: movement.Terrain,
	pending: { Request },
	budget: number,
	spent: number,
	failed: { [string]: number },
	tick: number,
}

local pathqueue = {}

function pathqueue.new(terrain: movement.Terrain, budget: number?): Queue
	return {
		terrain = terrain,
		pending = {},
		budget = budget or tune.number(tuning, "path_nodes_per_step"),
		spent = 0,
		failed = {},
		tick = 0,
	}
end

function pathqueue.request(
	q: Queue,
	ax: number,
	az: number,
	bx: number,
	bz: number,
	done: ({ movement.Point }?) -> ()
)
	table.insert(q.pending, { ax = ax, az = az, bx = bx, bz = bz, done = done })
end

local function search(q: Queue, ax: number, az: number, bx: number, bz: number): { movement.Point }?
	local k = string.format("%d,%d>%d,%d", math.floor(ax), math.floor(az), math.floor(bx), math.floor(bz))
	local until_ = q.failed[k]
	if until_ and until_ > q.tick then
		return nil
	end
	local path, n = pathing.find(q.terrain, ax, az, bx, bz)
	q.spent += n
	if not path then
		q.failed[k] = q.tick + 50
	end
	return path
end

-- Starts a new step and serves queued requests. At least one request is served per step.
function pathqueue.step(q: Queue)
	q.tick += 1
	q.spent = 0
	if q.tick % 100 == 0 then
		table.clear(q.failed)
	end
	local served = 0
	while #q.pending > 0 and (served == 0 or q.spent < q.budget) do
		local r = table.remove(q.pending, 1) :: Request
		served += 1
		r.done(search(q, r.ax, r.az, r.bx, r.bz))
	end
end

-- Immediate pather for party movement.
function pathqueue.immediate(q: Queue): movement.Pather
	return function(ax, az, bx, bz)
		return search(q, ax, az, bx, bz)
	end
end

return pathqueue
