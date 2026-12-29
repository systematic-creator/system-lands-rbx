--!strict
-- Stealth save records (B126, B135, spec 5.3). Only active records are kept; an empty section is omitted.

local codec = require("../../save/codec")
local knockout = require("./knockout")
local carry = require("./carry")

local save = {}
save.MAX_BYTES = 4000
save.MAX_PAID = 32
save.MAX_MET = 8

local function r(v: number): number
	return math.floor(v * 100 + 0.5) / 100
end
local function some(t: any): any
	return if next(t) ~= nil then t else nil
end

-- Records a rewarded stealth event once. Returns false if it was already paid.
function save.pay(s: any, key: string): boolean
	if table.find(s.paid, key) then
		return false
	end
	table.insert(s.paid, key)
	while #s.paid > save.MAX_PAID do
		table.remove(s.paid, 1)
	end
	return true
end

-- Trims optional records until the section fits. Knockouts, plans and cooldowns stay.
function save.trim(out: any): any
	local function big(): boolean
		return #codec.encode(out) > save.MAX_BYTES
	end
	while out.met and #out.met > 0 and (#out.met > save.MAX_MET or big()) do
		table.remove(out.met, 1)
	end
	if out.met and #out.met == 0 then
		out.met = nil
	end
	while out.paid and #out.paid > 0 and big() do
		table.remove(out.paid, 1)
	end
	if out.paid and #out.paid == 0 then
		out.paid = nil
	end
	return out
end

function save.write(arena: any, out: any): any
	local s = arena.stealth
	local ko, held, sneak, spared, calls, hit = {}, {}, {}, {}, {}, {}
	for _, f in arena.list do
		if f.crowd then
			continue
		end
		if f.state == "ko" then
			ko[f.id] = { t = r(f.ko) }
		elseif f.immune then
			ko[f.id] = { t = 0, imm = r(f.immune) }
		end
		if f.carrying then
			held[f.id] = f.carrying
		end
		if f.side == "party" and f.mover.sneaking and not f.autoSneak then
			table.insert(sneak, f.id)
		end
		if f.spared then
			table.insert(spared, f.id)
		end
		if f.ambushed and f.side == "foe" then
			table.insert(hit, f.id)
		end
	end
	for id, c in s.calls do
		table.insert(calls, { id = id, t = r(c.left), at = { r(c.x), r(c.z) }, tgt = c.tgt })
	end
	out.ko, out.carry, out.sneak, out.spared, out.calls =
		some(ko), some(held), some(sneak), some(spared), some(calls)
	out.paid = some(table.clone(s.paid))
	out.plan = nil
	if s.plan then
		local list = {}
		for id, o in s.plan.orders do
			list[id] = { k = o.kind, tgt = o.target }
		end
		out.plan = { mode = s.plan.mode, live = s.plan.live, o = list }
	end
	local amb = out.ambush or {}
	amb.hit = some(hit)
	out.ambush = some(amb)
	return save.trim(out)
end

function save.read(arena: any, rec: any?)
	local s = arena.stealth
	local v = rec or {}
	s.paid = table.clone(v.paid or {})
	for id, k in v.ko or {} do
		local f = arena.byId[id]
		if f and f.side == "foe" then
			if k.t > 0 then
				knockout.apply(f, k.t)
			else
				f.state, f.immune = "up", k.imm
			end
		end
	end
	-- A "ko" fighter without a timer would never wake.
	for _, f in arena.list do
		if f.state == "ko" and not f.ko then
			knockout.apply(f, 1)
		end
		if f.meter and (f.meter.state == "Alerted" or f.meter.state == "Searching") then
			f.called = true
		end
	end
	for id, tid in v.carry or {} do
		local f, t = arena.byId[id], arena.byId[tid]
		if f and t and f.side == "party" and f.state == "up" and t.state == "ko" and not t.carriedBy then
			carry.attach(f, t)
		end
	end
	for _, id in v.sneak or {} do
		if arena.byId[id] then
			arena.byId[id].mover.sneaking = true
		end
	end
	for _, id in v.spared or {} do
		local f = arena.byId[id]
		if f then
			f.hostile, f.spared = false, true
		end
	end
	for _, c in v.calls or {} do
		s.calls[c.id] = { left = c.t, x = c.at[1], z = c.at[2], tgt = c.tgt }
	end
	for _, id in (v.ambush and v.ambush.hit) or {} do
		if arena.byId[id] then
			arena.byId[id].ambushed = true
		end
	end
	if v.plan then
		local list = {}
		for id, o in v.plan.o do
			if arena.byId[id] and arena.byId[o.tgt] then
				list[id] = { kind = o.k, target = o.tgt }
			end
		end
		if next(list) then
			s.plan = { mode = v.plan.mode, live = v.plan.live == true, orders = list, t = 0 }
		end
	end
end

return save
