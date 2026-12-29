--!strict
-- Companion autonomy settings (B138, B140, spec 3.23, D65).

local d: any = {}
d.DEFAULT = "Aggressive"
d.MAX_RULES = 2

local presets: { any } = {
	{ id = "Aggressive", reach = 12, text = "Fights enemies up to 12 tiles from the leader." },
	{ id = "Defensive", reach = 4, text = "Guards the leader and blocks incoming strikes." },
	{ id = "Support", reach = 6, heal = 0.5, text = "Revives and heals allies first." },
	{ id = "Cautious", reach = 6, flee = 0.4, text = "Keeps distance and falls back under 40% Health." },
	{ id = "Stealthy", reach = 8, text = "Sneaks near enemies and strikes those busy with others." },
}
d.presets = presets
local rules: { any } = {
	{ id = "heal_ally", text = "Heal any ally under 40%", below = 0.4 },
	{ id = "heal_self", text = "Heal self under 30%", below = 0.3 },
	{ id = "focus", text = "Attack the leader's target" },
	{ id = "weakest", text = "Attack the weakest enemy" },
	{ id = "protect", text = "Attack whoever hits an ally" },
	{ id = "flee", text = "Fall back under 25%", below = 0.25 },
}
d.rules = rules
d.fromStance = {
	Balanced = "Aggressive",
	Guard = "Defensive",
	Hold = "Defensive",
	["Keep distance"] = "Cautious",
	Passive = "Cautious",
}
d.heal = { item = "item.bandage", share = 0.25, cooldown = 8, reach = 2, last = 0.25 }
d.sneakNear = 16

local jobs: { any } = {
	{ id = "gather", name = "Gather", rank = 2 },
	{ id = "craft", name = "Craft", rank = 3 },
	{ id = "cook", name = "Cook", rank = 3 },
	{ id = "guard", name = "Guard" },
	{ id = "train", name = "Train", rank = 4 },
	{ id = "rest", name = "Rest", rank = 4 },
}
d.jobs = jobs
d.slots = { W = "Work", F = "Free", S = "Sleep" }
d.schedules = {
	{ id = "day", name = "Day shift", day = "SSSSSS" .. "FF" .. "WWWWWWWWW" .. "FFFFF" .. "SS" },
	{ id = "night", name = "Night watch", day = "WWWWWW" .. "FF" .. "SSSSSSSS" .. "FFFF" .. "WWWW" },
	{ id = "easy", name = "Easy day", day = "SSSSSSS" .. "FF" .. "WWWWWW" .. "FFFFFFF" .. "SS" },
}

d.preset, d.rule, d.job, d.schedule = {}, {}, {}, {}
for _, x in d.presets do
	d.preset[x.id] = x
end
for _, x in d.rules do
	d.rule[x.id] = x
end
for _, x in d.jobs do
	d.job[x.id] = x
end
for _, x in d.schedules do
	d.schedule[x.id] = x
end

return d
