--!strict
-- Assembles an authored Valewood world (M3). Worlds saved before M3 keep the test layout.

local valewood = require("../sim/valewood")
local bind = require("../sim/quests_bind")
local party = require("../sim/party")
local overworld = require("./overworld")
local combat = require("./combat")
local sheets = require("./sheets")
local stealth = require("./stealth")
local autonomy = require("./autonomy")
local rescue = require("./rescue")
local guidance = require("../sim/guidance")
local creation = require("../system/creation")

local opening = {}
opening.FLAG = "valewood"

function opening.is(payload: any): boolean
	local flags = payload.player and payload.player.flags
	return flags ~= nil and flags[opening.FLAG] == true
end

function opening.new(play: any, seed: number): any
	local cleared = {}
	local st = overworld.new(play, seed, valewood.newWorld(seed, cleared))
	local ow = st.extra.overworld
	ow.cleared = cleared
	ow.startX, ow.startZ = valewood.spot("start")
	st.extra.authored = true
	return st
end

function opening.populate(st: any)
	local x, z = valewood.spot("start")
	local m = party.add(st.party, "m1", "Lost Wanderer", x, z)
	m.mover.facingX, m.mover.facingZ = 1, 0
	party.control(st.party, "m1")
end

function opening.setup(st: any): any
	local w, ow = st.extra.world, st.extra.overworld
	w.base.player.flags = w.base.player.flags or {}
	w.base.player.flags[opening.FLAG] = true
	for id, pt in valewood.points do
		if pt.block and w.base.quests.f and w.base.quests.f["use:" .. id] then
			ow.cleared[id] = true
		end
	end
	table.clear(ow.world.cells)
	overworld.install(st)
	local a = combat.install(st, ow.startX, ow.startZ)
	a.field.blocks = function(tx, tz)
		return valewood.opaque(ow.world, tx, tz)
	end
	a.field.cover = function(tx, tz)
		return valewood.covered(ow.world, tx, tz)
	end
	for _, l in valewood.lights do
		table.insert(a.field.lights, { x = l.x, z = l.z })
	end
	sheets.install(st, ow.startX, ow.startZ)
	local s = stealth.install(st)
	bind.install(st)
	autonomy.install(st)
	rescue.install(st)
	guidance.install(st)
	creation.install(st)
	return s
end

return opening
