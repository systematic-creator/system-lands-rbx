--!strict
-- Recycles rig anchors within the tier caps (B035, spec 5.2). At most 2 new rigs are made per frame.

local rigpool = {}

export type Pool = {
	live: { [string]: any },
	free: { any },
	made: number,
	cap: number,
	make: () -> any,
	bind: (any, string) -> (),
	park: (any) -> (),
}

function rigpool.new(cap: number, make: () -> any, bind: (any, string) -> (), park: (any) -> ()): Pool
	return { live = {}, free = {}, made = 0, cap = cap, make = make, bind = bind, park = park }
end

-- Brings the pool in line with the wanted IDs. Returns how many are still waiting.
local scratch: { [string]: boolean } = {}

function rigpool.sync(p: Pool, wanted: { string }, perFrame: number?): number
	local want: { [string]: boolean } = scratch
	table.clear(want)
	for i = 1, math.min(#wanted, p.cap) do
		want[wanted[i]] = true
	end
	local count = 0
	for id, rig in p.live do
		if want[id] then
			count += 1
		else
			p.live[id] = nil
			p.park(rig)
			table.insert(p.free, rig)
		end
	end
	local budget, waiting = perFrame or 2, 0
	for i = 1, math.min(#wanted, p.cap) do
		local id = wanted[i]
		if p.live[id] then
			continue
		end
		if budget <= 0 then
			waiting += 1
			continue
		end
		local rig = table.remove(p.free)
		if not rig then
			rig = p.make()
			p.made += 1
		end
		budget -= 1
		p.bind(rig, id)
		p.live[id] = rig
	end
	return waiting
end

return rigpool
