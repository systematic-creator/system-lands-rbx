--!strict
-- Shared fixture for combat tests.
local movement = require("../../shared/sim/movement")
local rng = require("../../shared/core/rng")
local stats = require("../../shared/system/stats")
local creatures = require("../../shared/data/creatures")
local actions = require("../../shared/sim/combat/actions")
local encounter = require("../../shared/sim/combat/encounter")
local sight = require("../../shared/sim/stealth/sight")

local x = {}
function x.road(_a: number, _b: number): string
	return "ROAD_OPEN"
end
function x.new(seed: number?): any
	return encounter.new(
		x.road,
		movement.directPather(x.road),
		sight.field(function()
			return false
		end),
		rng.newStream(seed or 7, "combat")
	)
end
function x.ally(a: any, id: string, px: number, pz: number, weapon: string?): any
	local f = actions.fighter(
		id,
		"party",
		movement.new(px, pz),
		stats.base(),
		creatures.weapons[weapon or "item.stone_knife"]
	)
	encounter.add(a, f)
	return f
end
function x.foe(a: any, id: string, def: string, px: number, pz: number): any
	local f = encounter.foe(id, def, px, pz)
	encounter.add(a, f)
	return f
end
return x
