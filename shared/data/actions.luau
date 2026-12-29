--!strict
-- Basic stealth actions (B120-B122, B133, spec 3.22). Every character has them and none uses a skill slot.

local a: any = {}

-- Reach is measured between centres. The spec's "within 1 tile" gets a little slack for touch and stick play (new).
a.reach = 1.5
a.approach = 24

a.knockout = {
	name = "Knock out",
	seconds = 1.2,
	fatigue = 2,
	silentCancel = 0.4,
	interruptNoise = 4,
	lasts = 60,
	wakeBy = 2,
	immune = 30,
	wakeMeter = 60,
	lawful = "Hostile — no crime",
}
a.pickup = { name = "Pick up", seconds = 1 }
a.setdown = { name = "Set down", seconds = 0.5 }
a.distract = { name = "Distract", seconds = 1, range = 6, radius = 6, cooldown = 8, meter = 60 }
a.ambush = {
	name = "Ambush",
	startDelay = 0.2,
	remind = 30,
	adjust = 2,
	targetDelay = 0.5,
	again = 60,
	solo = 12,
	giveUp = 30, -- (new) a member who cannot get into position gives up
}
a.alert = { seconds = 1, radius = 8, meter = 80 }
a.noise = {
	sneak = 1.5,
	walk = 4,
	sprint = 8,
	fill = { sneak = 20, walk = 30, sprint = 60 },
	perStealth = 0.05,
	perStat = 0.025,
	floor = 0.75,
	terrain = 1,
	heavy = 1,
	shot = 8,
}

return a
