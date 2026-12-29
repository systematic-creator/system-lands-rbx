--!strict
-- The 12 core stats in fixed order (B030, spec 3.4, D62). PERCEPTION is appended last.

return {
	order = {
		"STR",
		"DEX",
		"CON",
		"WIS",
		"INT",
		"END",
		"CHA",
		"VITALITY",
		"AGILITY",
		"REFLEX",
		"WILLPOWER",
		"PERCEPTION",
	},
	names = {
		STR = "Strength",
		DEX = "Dexterity",
		CON = "Constitution",
		WIS = "Wisdom",
		INT = "Intelligence",
		END = "Endurance",
		CHA = "Charisma",
		VITALITY = "Vitality",
		AGILITY = "Agility",
		REFLEX = "Reflex",
		WILLPOWER = "Willpower",
		PERCEPTION = "Perception",
	} :: { [string]: string },
	-- Creation budget and one-tap spreads (B136, spec 3.4).
	freePoints = 10,
	freeCap = 5,
	spreads = {
		Fighter = { STR = 3, DEX = 3, VITALITY = 2, CON = 2 },
		Caster = { INT = 5, WIS = 5 },
		Scout = { AGILITY = 3, DEX = 3, REFLEX = 2, PERCEPTION = 2 },
	} :: { [string]: { [string]: number } },
}
