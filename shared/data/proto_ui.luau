--!strict
-- Sample content for the S5 interface (spec 6: S5 uses prototype data where the full system
-- comes later). Names, IDs and tags come from spec section 4. M1-M3 replace this file.

local p: any = {}

p.paths = {
	{
		id = "path.hunter.class",
		name = "Hunter",
		kind = "Class",
		slot = "Class",
		steps = 4,
		need = 20,
		tier = 1,
		unit = "Insight",
		source = "Insight from other Paths",
		tags = { "disc.martial", "role.combat", "role.stealth", "form.bow", "form.track", "form.hunt" },
		score = { "form.bow", "form.track", "form.hunt", "role.stealth" },
		rewards = { "High-tier reward: Deepened Mark" },
	},
	{
		id = "path.trailwise.basic",
		name = "Path of the Trailwise",
		kind = "General",
		slot = "Shared",
		steps = 14,
		need = 30,
		tier = 2,
		unit = "steps",
		source = "Explore a cell, observe something new, or slip past a hostile group unseen",
		tags = { "role.noncombat", "role.exploration", "form.observe", "form.track" },
		rewards = { "Wayfinder: 20% less Fatigue on roads" },
	},
	{
		id = "path.bow.basic",
		name = "Path of the Bow",
		kind = "General",
		slot = "Shared",
		steps = 6,
		need = 10,
		tier = 1,
		unit = "steps",
		source = "Each bow hit on a valid target",
		tags = { "disc.martial", "role.combat", "form.bow", "form.ranged" },
		rewards = {},
	},
	{
		id = "path.quiet_step.basic",
		name = "Path of the Quiet Step",
		kind = "Profession",
		slot = "Shared",
		steps = 3,
		need = 10,
		tier = 1,
		unit = "steps",
		source = "Each Stealth practice",
		tags = { "role.noncombat", "role.stealth" },
		rewards = {
			"I. Soft Tread: sneak noise -0.25 tile",
			"II. +1 Agility",
			"Further tiers are not available in this version",
		},
	},
	{
		id = "path.bushcraft.basic",
		name = "Path of the Bushcraft",
		kind = "Profession",
		slot = nil,
		steps = 0,
		need = 10,
		tier = 1,
		unit = "steps",
		source = "Gather plants or wood and craft by hand",
		tags = { "role.noncombat", "role.gathering" },
		rewards = { "Herbal Pocket: +10% herb yield", "Dry Store: +2 days" },
	},
	{
		id = "path.close_guard.basic",
		name = "Path of the Close Guard",
		kind = "General",
		slot = nil,
		steps = 0,
		need = 10,
		tier = 1,
		unit = "steps",
		source = "Melee hits and blocks",
		tags = { "disc.martial", "role.combat", "role.defense", "form.melee" },
		rewards = {
			"I. -5% Fatigue from blocking",
			"II. +1 Strength",
			"III. Heavy Swing skill",
			"IV. +1 Vitality",
			"V. Firm Footing: +10% heavy attack damage",
		},
	},
}

p.quests = {
	{
		id = "quest.vw.wake",
		name = "A Strange Morning",
		state = "Active",
		tracked = true,
		goal = "Walk east along the road.",
		tags = { "errand.main", "role.exploration" },
	},
	{
		id = "quest.vw.tavi",
		name = "Tavi's Lost Notes",
		state = "Offered",
		goal = "Find Tavi's notebook.",
		tags = { "errand.side", "errand.retrieve", "role.exploration" },
	},
}

p.growth = {
	{ name = "Observation", level = 2, rank = "Novice", have = 8, need = 30 },
	{ name = "Stealth", level = 1, rank = "Novice", have = 3, need = 15 },
}

p.people = {
	{
		id = "npc.tavi_orrel",
		name = "Tavi Orrel",
		look = "Young collector",
		job = "Collector",
		gear = "Walking staff",
		home = "The road junction",
		family = "Orrel cousin",
		personality = "Curious",
		traits = { "Hearth-minded" },
		publicPath = "Path of the Trailwise",
		paths = { "Path of the Trailwise, Tier I" },
		history = { "Began collecting along the junction road" },
		profs = { "Observation 3", "Tracking 1" },
		concerns = "Lost a notebook",
		join = "Open to joining once the notebook is found",
		skills = { "None yet" },
		ties = { "Tomas Orrel (cousin)", "Edda Orrel (cousin)" },
		alloc = { WIS = 3, END = 3 },
		tags = { "kind.person", "age.adult", "role.exploration", "role.gathering", "form.observe" },
		dx = 3,
		dz = -3,
		talk = {
			start = {
				text = "Oh! Hello. I'm Tavi. Have you seen a notebook on the road?",
				options = {
					{ label = "What happened to it?", next = "notes", gain = 1 },
					{ label = "Tell me about yourself.", next = "self", gain = 2 },
					{ label = "Goodbye." },
				},
			},
			notes = {
				text = "I set it down while looking at some tracks. Everything I've learned is in there.",
				options = {
					{ label = "I'll keep an eye out.", next = "thanks", gain = 2 },
					{ label = "Goodbye." },
				},
			},
			self = {
				text = "I collect odd things and write them down. My cousins farm further east.",
				options = {
					{ label = "What happened to your notebook?", next = "notes", gain = 1 },
					{ label = "Goodbye." },
				},
			},
			thanks = {
				text = "Thank you! If you find it, I'd gladly travel with you for a while.",
				options = {
					{ label = "Count on me.", gain = 3 },
					{ label = "Goodbye." },
				},
			},
		},
	},
	{
		id = "npc.brenna_hollis",
		name = "Brenna Hollis",
		look = "Trader",
		job = "General trader",
		gear = "Pack and ledger",
		home = "Asterisk",
		family = "Hollis household",
		personality = "Practical",
		traits = { "Careful with coin" },
		publicPath = "Path of the Trader",
		paths = { "Path of the Trader, Tier II" },
		history = { "Opened the first stall at Asterisk" },
		profs = { "Observation 2" },
		concerns = "Keeping the stall stocked",
		join = "Tied to her stall at Asterisk",
		skills = { "None yet" },
		ties = { "Rian Assel (owes her 25 tallies)" },
		alloc = { CHA = 3, WIS = 3 },
		tags = { "kind.person", "age.adult", "role.social", "civic.vendor", "form.trade", "elem.earth" },
		dx = 5,
		dz = 3,
		merchant = true,
		talk = {
			start = {
				text = "Welcome. Brenna Hollis. Need supplies for the road?",
				options = {
					{ label = "Let's trade.", trade = true },
					{ label = "How is business?", next = "news", gain = 1 },
					{ label = "Goodbye." },
				},
			},
			news = {
				text = "Busy, with Asterisk going up. Wood and stone never sit long.",
				options = {
					{ label = "Let's trade.", trade = true },
					{ label = "Goodbye." },
				},
			},
		},
	},
}

p.stock = {
	{ "item.wood", 10 },
	{ "item.berries", 10 },
	{ "item.bandage", 4 },
	{ "item.arrow", 20 },
	{ "item.stone_knife", 1 },
	{ "item.stone_axe", 1 },
}
p.cash = 200

p.creatures = {
	["creature.fernback_deer"] = { role = "Prey", behavior = "Flees when startled", food = "Berries" },
	["creature.greyroot_hound"] = { role = "Predator", behavior = "Harries its target", food = "Raw meat" },
	["creature.greyroot_hound_weak"] = { role = "Predator", behavior = "Harries its target" },
	["creature.mossbell"] = { role = "Sentinel", behavior = "Warns, then charges" },
	["creature.hearth_sheep"] = { role = "Livestock", behavior = "Grazes calmly" },
}

p.guide = {
	{
		title = "Views",
		text = "Switch between direct control and the top-down view. Time keeps running until you pause.",
	},
	{
		title = "Planning",
		text = "Pause in top-down and queue up to four orders for each member. They start when you resume.",
	},
	{
		title = "Sneaking",
		text = "Sneaking halves your speed and slows how fast watchers notice you. Sprinting ends it.",
	},
	{
		title = "Filters",
		text = "Chips from one family widen a list. Chips from different families narrow it.",
	},
}

return p
