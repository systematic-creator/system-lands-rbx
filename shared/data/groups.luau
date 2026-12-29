--!strict
-- Households, houses, clans and factions of Valewood (B076, spec 4.3).

local g: any = {}

g.factions = {
	["faction.hearth_council"] = { name = "Hearth Council" },
	["faction.survey_guild"] = { name = "Survey Guild" },
	["faction.barkcutters"] = { name = "Barkcutters" },
}

g.groups = {
	["house.ashwood"] = { name = "House Ashwood", kind = "house", head = "npc.lessa_ashwood" },
	["house.durn"] = {
		name = "House Durn",
		kind = "house",
		head = "npc.pell_durn",
		faction = "faction.survey_guild",
	},
	["house.mossel"] = {
		name = "House Mossel",
		kind = "house",
		head = "npc.halen_mossel",
		faction = "faction.hearth_council",
	},
	["clan.reedbank"] = {
		name = "Reedbank Circle",
		kind = "clan",
		head = "npc.iven_alder",
		faction = "faction.hearth_council",
	},
}

return g
