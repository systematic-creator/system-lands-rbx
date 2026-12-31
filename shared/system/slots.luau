--!strict
-- Sparse string keys survive JSON round trips even after a slot is freed.
local slots = {}
function slots.available(s)
	local out = { "class" }
	for i = 1, if s.extra then 5 else 4 do
		table.insert(out, "shared" .. i)
	end
	if s.profession then
		table.insert(out, "profession")
	end
	return out
end

-- now is cumulative unpaused seconds, including play before save.
function slots.change(s, key, id, now, inCombat)
	if inCombat or not table.find(slots.available(s), key) then
		return false
	end
	local old = s.active[key]
	if old == id or (old and (s.locks[key] or 0) > now) then
		return false
	end
	if id then
		local row = s.rows[id]
		if not row or row.completed or row.slot then
			return false
		end
		if
			(row.kind == "Class") ~= (key == "class") or (key == "profession" and row.kind ~= "Profession")
		then
			return false
		end
	end
	if old then
		local row = s.rows[old]
		row.slot = nil
		row.dormant = true
		row.steps = row.floor
		s.locks[key] = now + 600
	end
	s.active[key] = id
	if id then
		s.rows[id].slot = key
		s.rows[id].dormant = nil
	end
	return true
end

function slots.reached(s, row)
	if row.kind == "Profession" and row.tier >= 3 and row.slot ~= "profession" then
		s.profession = true
	end
	if row.tier == 5 then
		if row.kind == "Class" then
			s.extra = true
		end
		s.active[row.slot] = nil
		s.locks[row.slot] = nil
		row.slot = nil
		row.completed = true
	end
end
return slots
