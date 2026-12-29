--!strict
-- Decides what each snapshot carries (B036, spec 5.2 and 3.22).
-- Distant rigs and idle notice meters refresh at lower rates. Hidden actors are never sent.

local replicate = {}

export type Cache = { tick: number, foes: { [string]: any } }

function replicate.new(): Cache
	return { tick = 0, foes = {} }
end

local function engaged(f: any): boolean
	return f.notice == "Alerted" or f.notice == "Searching" or f.act ~= nil
end

function replicate.filter(c: Cache, snap: any): any
	local cb = snap.combat
	if not cb then
		return snap
	end
	c.tick += 1
	local out, keep = {}, {}
	for _, f in cb.foes do
		if f.hidden then
			continue
		end
		local old = c.foes[f.id]
		local row = f
		if old and old.state == f.state and not engaged(f) and not engaged(old) then
			local every = if f.far then 5 else 2
			if c.tick % every ~= 0 then
				row = old
			end
		end
		keep[f.id] = row
		table.insert(out, row)
	end
	c.foes = keep
	cb.foes = out
	return snap
end

-- Drops hit and miss events about actors the client cannot see.
function replicate.events(list: { any }, arena: any): { any }
	if not arena or #list == 0 then
		return list
	end
	local out = {}
	for _, e in list do
		if e.type == "Hit" or e.type == "Miss" then
			local a, b = arena.byId[e.id], arena.byId[e.target]
			if (a and a.hidden) or (b and b.hidden) then
				continue
			end
		end
		table.insert(out, e)
	end
	return out
end

return replicate
