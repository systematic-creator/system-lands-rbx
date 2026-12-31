--!strict
-- Survival and treatment (B067, spec 3.12).
local medicine = table.freeze({ ["item.bandage"] = 1, ["item.herbal_poultice"] = 1 })
local bandage = table.freeze({ ["item.bandage"] = 1 })

return {
	chanceScale = { Relaxed = 0.5, Standard = 1, Harsh = 1.5 },
	stats = {
		["injury.lasting_arm"] = { "STR", "DEX" },
		["injury.lasting_leg"] = { "AGILITY", "REFLEX" },
	},
	treatmentSeconds = 3,
	visitCost = 10,
	supplies = {
		["wound.sore_arm"] = bandage,
		["wound.sore_leg"] = bandage,
		["wound.serious"] = medicine,
		["injury.lasting_arm"] = medicine,
		["injury.lasting_leg"] = medicine,
	},
}
