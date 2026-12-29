--!strict
-- Fixture for authored-world tests.
local f = require("./fixture")
local k = require("./sneaky")
local play = require("../../shared/api/play")
local opening = require("../../shared/api/opening")
local goods = require("../../shared/api/goods")
local serialize = require("../../shared/save/serialize")
local schema = require("../../shared/schema/save")
local codec = require("../../shared/save/codec")
local v = require("../../shared/sim/valewood")

local s: any = { cmd = k.cmd, play = k.play }

function s.new(): (any, any)
	local st = opening.new(play, 5)
	opening.populate(st)
	local w = serialize.attach(st, f.W1, 5)
	serialize.giveStartingKit(w, "m1")
	opening.setup(st)
	goods.install(st)
	return st, st.extra.story
end

function s.reload(st: any): (any, any)
	local p = codec.decode(codec.encode(serialize.write(st)))
	local ok, why = schema.validate(p, f.index)
	assert(ok, why)
	assert(opening.is(p))
	local st2 = opening.new(play, 5)
	serialize.read(st2, f.W1, p)
	opening.setup(st2)
	goods.install(st2)
	return st2, st2.extra.story
end

function s.at(st: any, x: number, z: number)
	for i, m in st.party.members do
		m.mover.x, m.mover.z = x - (i - 1) * 0.3, z
	end
	k.play(st, 0.6)
end

function s.use(st: any, id: string): { any }
	local pt = v.points[id]
	s.at(st, pt.x - 0.5, pt.z + 0.5)
	local ok, why, out = k.cmd(st, { type = "Interact" })
	assert(ok, why)
	return out
end

local function sheet(out: { any }): any
	local body = nil
	for _, e in out do
		if e.type == "Sheet" then
			body = e.body
		end
	end
	return body
end

function s.talk(st: any, id: string): any
	local rec = st.extra.story.recs[id]
	if not st.party.byId[id] then
		s.at(st, rec.x, rec.z)
	end
	local ok, why, out = k.cmd(st, { type = "Talk", id = id, choice = 0 })
	assert(ok, why)
	return sheet(out)
end
s.sheet = sheet

function s.pick(st: any, d: any, text: string): any
	for i, o in d.options do
		if string.find(o, text, 1, true) then
			local ok, why, out = k.cmd(st, { type = "Talk", id = d.id, choice = i })
			assert(ok, why)
			return sheet(out)
		end
	end
	error("no option " .. text .. " in " .. table.concat(d.options, " | "))
end

return s
