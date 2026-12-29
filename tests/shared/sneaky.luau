--!strict
-- Fixture for stealth tests.
local x = require("./arena")
local f = require("./fixture")
local stealth = require("../../shared/api/stealth")
local encounter = require("../../shared/sim/combat/encounter")
local play = require("../../shared/api/play")
local combat = require("../../shared/api/combat")
local sheets = require("../../shared/api/sheets")
local goods = require("../../shared/api/goods")
local commands = require("../../shared/api/commands")
local party = require("../../shared/sim/party")
local serialize = require("../../shared/save/serialize")

local k: any = { C = "tpl.npc.barkcutter" }

-- Ally at (0, 1) behind a guard at (0, 0) who faces -z.
function k.arena(): (any, any, any)
	local a = x.new()
	stealth.attach(a)
	local me = x.ally(a, "m1", 0.5, 1.5)
	me.mover.sneaking = true
	local e = x.foe(a, "e1", k.C, 0.5, 0.5)
	e.homeFx, e.homeFz = 0, -1
	return a, me, e
end

function k.run(a: any, secs: number)
	for _ = 1, math.floor(secs * 10 + 0.5) do
		encounter.step(a, 0.1)
		stealth.step(a, 0.1)
	end
end

local function wire(st: any)
	goods.install(st)
	combat.install(st, 50.5, 50.5)
	sheets.install(st, 50.5, 50.5)
	stealth.install(st)
end

function k.world(n: number?): (any, any)
	local st = play.new(f.road)
	for i = 1, n or 1 do
		party.add(st.party, "m" .. i, "M" .. i, 50.5 + (i - 1) * 2, 50.5)
	end
	party.control(st.party, "m1")
	serialize.attach(st, f.W1, 5)
	wire(st)
	return st, st.extra.combat
end

function k.reload(st: any): (any, any)
	local schema = require("../../shared/schema/save")
	local codec = require("../../shared/save/codec")
	local p = codec.decode(codec.encode(serialize.write(st)))
	local ok, why = schema.validate(p, f.index)
	assert(ok, why)
	local st2 = play.new(f.road)
	serialize.read(st2, f.W1, p)
	wire(st2)
	return st2, st2.extra.combat
end

function k.guard(st: any, id: string, px: number, pz: number): any
	local e = combat.addFoe(st, id, k.C, px, pz)
	e.homeFx, e.homeFz = 0, -1
	combat.assignTiers(st)
	return e
end

function k.cmd(st: any, c: any): (boolean, any, { any })
	local ok, why = commands.validate(c)
	assert(ok, why)
	local out = {}
	local done, err = st.commands[c.type](c, out)
	return done, err, out
end

function k.play(st: any, secs: number): { any }
	local out = {}
	for _ = 1, math.floor(secs * 10 + 0.5) do
		play.step(st, 0.1, out)
	end
	return out
end

return k
