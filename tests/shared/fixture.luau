--!strict
-- Shared fixture for save tests.

local tags = require("../../shared/core/tags")
local registry = require("../../shared/data/tags")
local play = require("../../shared/api/play")
local party = require("../../shared/sim/party")
local serialize = require("../../shared/save/serialize")

local f = {}
f.index = tags.buildIndex(registry :: any)
f.W1 = "aaaaaaaaaaaaaaaaaaa1"
f.W2 = "bbbbbbbbbbbbbbbbbbb2"

function f.road(_x: number, _z: number): string
	return "ROAD_OPEN"
end

function f.world(id: string?): (any, any)
	local st = play.new(f.road)
	party.add(st.party, "m1", "Leader", 10.5, 10.5)
	party.add(st.party, "m2", "Ally", 9.5, 12)
	party.control(st.party, "m1")
	local w = serialize.attach(st, id or f.W1, 42)
	serialize.giveStartingKit(w, "m1")
	return st, w
end

function f.payload(id: string?): any
	return serialize.write((f.world(id)))
end

return f
