--!strict
-- Quest state machine (B072, spec 3.6). Pure data: the world reports facts and the engine reacts.
--
-- A definition is { id, name, tags, auto?, needs?, steps = { { text, any = { fact... }, at? } }, reward? }.
-- Facts are remembered even before a quest starts, so objectives done early count.

local q: any = {}
q.STATES = { "Lead", "Offered", "Active", "Completed", "Declined", "Abandoned", "Failed" }
q.MAX_PINS = 2

function q.new(defs: { any }, saved: any?): any
	local e: any = { defs = defs, byId = {}, s = {}, facts = {}, pins = {}, out = {} }
	for _, d in defs do
		e.byId[d.id] = d
	end
	if saved then
		e.s = saved.s or {}
		e.facts = saved.f or {}
		e.track = saved.t
		e.pins = saved.p or {}
	end
	return e
end

function q.save(e: any): any
	return { s = e.s, f = e.facts, t = e.track, p = e.pins }
end

function q.state(e: any, id: string): string?
	return e.s[id]
end

function q.is(e: any, id: string, state: string): boolean
	return e.s[id] == state
end

function q.ready(e: any, id: string): boolean
	local d = e.byId[id]
	if not d then
		return false
	end
	for _, n in d.needs or {} do
		if not e.facts[n] then
			return false
		end
	end
	return true
end

function q.stepDone(e: any, step: any): boolean
	for _, f in step.any do
		if e.facts[f] then
			return true
		end
	end
	return false
end

-- The first unfinished step, or nil.
function q.current(e: any, id: string): any
	for _, s in e.byId[id].steps do
		if not q.stepDone(e, s) then
			return s
		end
	end
	return nil
end

local function set(e: any, id: string, state: string)
	e.s[id] = state
	if state ~= "Active" then
		if e.track == id then
			e.track = nil
		end
		local i = table.find(e.pins, id)
		if i then
			table.remove(e.pins, i)
		end
	end
	table.insert(e.out, { id = id, state = state })
end

local function retrack(e: any)
	if e.track then
		return
	end
	for _, d in e.defs do
		if e.s[d.id] == "Active" then
			e.track = d.id
			return
		end
	end
end

-- Starts automatic quests and completes finished ones until nothing changes.
function q.settle(e: any)
	local moved = true
	while moved do
		moved = false
		for _, d in e.defs do
			if d.auto and e.s[d.id] == nil and q.ready(e, d.id) then
				set(e, d.id, "Active")
				moved = true
			end
			if e.s[d.id] == "Active" and not q.current(e, d.id) then
				e.facts["done:" .. d.id] = true
				set(e, d.id, "Completed")
				moved = true
			end
		end
	end
	retrack(e)
end

function q.fact(e: any, f: string): boolean
	if e.facts[f] then
		return false
	end
	e.facts[f] = true
	q.settle(e)
	return true
end

function q.canTake(e: any, id: string): boolean
	local s = e.s[id]
	return q.ready(e, id)
		and (s == nil or s == "Lead" or s == "Offered" or s == "Declined" or s == "Abandoned")
end

function q.lead(e: any, id: string)
	if e.byId[id] and e.s[id] == nil then
		set(e, id, "Lead")
	end
end

function q.offer(e: any, id: string): boolean
	if not q.canTake(e, id) then
		return false
	end
	if e.s[id] ~= "Offered" then
		set(e, id, "Offered")
	end
	return true
end

function q.accept(e: any, id: string): boolean
	if not q.canTake(e, id) then
		return false
	end
	set(e, id, "Active")
	q.settle(e)
	return true
end

function q.decline(e: any, id: string): boolean
	if e.s[id] ~= "Offered" then
		return false
	end
	set(e, id, "Declined")
	return true
end

-- Only optional quests can be abandoned.
function q.abandon(e: any, id: string): boolean
	if e.s[id] ~= "Active" or e.byId[id].auto then
		return false
	end
	set(e, id, "Abandoned")
	retrack(e)
	return true
end

function q.fail(e: any, id: string)
	if e.byId[id] and e.s[id] ~= "Completed" then
		set(e, id, "Failed")
		retrack(e)
	end
end

function q.follow(e: any, id: string): boolean
	if e.s[id] ~= "Active" then
		return false
	end
	e.track = id
	return true
end

function q.pin(e: any, id: string): (boolean, string?)
	local i = table.find(e.pins, id)
	if i then
		table.remove(e.pins, i)
		return true, nil
	elseif e.s[id] ~= "Active" then
		return false, "Only active quests can be pinned"
	elseif #e.pins >= q.MAX_PINS then
		return false, "You can pin 2 quests"
	end
	table.insert(e.pins, id)
	return true, nil
end

function q.drain(e: any): { any }
	local out = e.out
	e.out = {}
	return out
end

return q
