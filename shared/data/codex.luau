--!strict
-- Valewood, B147. References only for lesson text, creature cards and tag definitions.
return {
	sections = { "Lessons", "Bestiary", "Glossary", "Lore", "Learned Knowledge" },
	-- IDs from guidance and rescue. The unnumbered guide notes retain their source order.
	lessons = {
		Controls = { "move", "use", "view", "system" },
		Adventuring = { "fight", "sneak", "cover", "meter", "distract", "knockout", "ambush" },
		Party = { "party" },
		World = { "camp" },
	},
	guideNotes = require("./proto_ui").guide,

	-- Difficulty 0 for the general hostile group (new) matches the species check.
	-- Observation reveals the canonical name and the observed subject's public tags.
	-- Resolve each card field only when learned on that variant. Taming notes require successful taming.
	bestiary = {
		{
			id = "creature.fernback_deer",
			difficulty = 0,
			cardFields = { "behavior", "food" },
			tamed = "Walk slowly when offering food. A sprint can spoil the approach.",
		},
		{
			id = "creature.greyroot_hound",
			variants = { "creature.greyroot_hound_weak" },
			difficulty = 0,
			cardFields = { "behavior", "food" },
			tamed = "Leave food four tiles away while the hound is alone, before it attacks.",
		},
		{ id = "creature.mossbell", difficulty = 0, cardFields = { "behavior" } },
		{ id = "creature.hearth_sheep", difficulty = 0, cardFields = { "behavior" } },
		{
			id = "tpl.npc.barkcutter",
			difficulty = 0,
			title = "Hostile groups",
			met = "Barkcutters fight up close or with bows. Watch for archers behind the front line.",
		},
	},

	-- A knowledge link is both the unlock and the source of the definition.
	glossary = {
		{ id = "goal", title = "Goal", start = true, text = "Your next task and the direction to travel." },
		{
			id = "interact",
			title = "Interact",
			start = true,
			text = "Use a nearby object or speak to someone.",
		},
		{
			id = "system_menu",
			title = "System menu",
			start = true,
			text = "Open this menu to check your party, progress and surroundings.",
		},
		{
			id = "codex",
			title = "Codex",
			start = true,
			text = "A record of lessons and discoveries in this world.",
		},
		{ id = "pause", title = "Pause", lesson = "view", text = "Stop time to plan your next orders." },
		{
			id = "queue",
			title = "Order queue",
			lesson = "view",
			text = "The actions a party member will take in sequence.",
		},
		{
			id = "path",
			title = "Path",
			lesson = "system",
			text = "A goal you advance by taking specific steps.",
		},
		{
			id = "journal",
			title = "Journal",
			lesson = "system",
			text = "Look here for quests, people and Runes.",
		},
		{
			id = "observation",
			title = "Observation",
			lesson = "system",
			text = "A skill that helps you spot details you might otherwise miss.",
		},
		{
			id = "inspection",
			title = "Inspection",
			lesson = "use",
			text = "A closer look at what you know about a person or object.",
		},
		{
			id = "bond",
			title = "Bond",
			lesson = "party",
			text = "The strength of your connection with a tamed animal.",
		},
		{
			id = "companion",
			title = "Companion",
			lesson = "party",
			text = "Someone who travels with you and can take orders.",
		},
		{
			id = "notice",
			title = "Notice meter",
			lesson = "meter",
			text = "A sign of how close a watcher is to spotting you.",
		},
		{
			id = "soft_cover",
			title = "Soft cover",
			lesson = "cover",
			text = "Brush that can hide you but does not stop a blow.",
		},
		{ id = "dodge", title = "Dodge", lesson = "fight", text = "A quick move out of an attack's reach." },
		{ id = "rest", title = "Rest", lesson = "camp", text = "Time spent recovering at camp." },
		{ id = "mana_dense", knowledge = "trait.mana_dense" },
		{ id = "prey", knowledge = "eco.prey" },
		{ id = "predator", knowledge = "eco.predator" },
		{ id = "tameable", knowledge = "bond.tameable" },
	},

	-- Each paragraph stands alone. Explored means discovery.EXPLORED for that site.
	lore = {
		{
			id = "loc.vw.clearing",
			paragraphs = {
				{
					explored = "loc.vw.clearing",
					text = "A practice stone stands among berry bushes and trees at the edge of the clearing.",
				},
			},
		},
		{
			id = "loc.vw.captors",
			paragraphs = {
				{
					explored = "loc.vw.captors",
					text = "Patches of brush break up the patrol route through the camp.",
				},
			},
		},
		{
			id = "site.vw.fenrahollow",
			paragraphs = {
				{
					explored = "site.vw.fenrahollow",
					text = "An old woodshed and a well still stand among the ruins.",
				},
				{
					heard = { speaker = "npc.gareth_ashwood", node = "self" },
					text = "Gareth remembers the village refusing a toll. The Barkcutters burned Fenrahollow, and Lessa led some villagers to safety.",
				},
			},
		},
		{
			id = "loc.vw.first_camp",
			paragraphs = {
				{
					explored = "loc.vw.first_camp",
					text = "The trees give way to meadow here. A sheltered fire offers a place to rest.",
				},
			},
		},
		{
			id = "loc.vw.asterisk",
			paragraphs = {
				{
					explored = "loc.vw.asterisk",
					text = "Asterisk has a workbench and a busy building yard. Notices offer work to travellers.",
				},
			},
		},
		{
			id = "site.vw.teaching_court",
			paragraphs = {
				{
					explored = "site.vw.teaching_court",
					text = "A cabinet with a dial survives among the ruins of the teaching court.",
				},
			},
		},
		{
			id = "site.vw.bellroot",
			paragraphs = {
				{
					explored = "site.vw.bellroot",
					text = "Beneath the forest lies a vault called Bellroot Cistern.",
				},
			},
		},
		{
			id = "site.vw.story_2",
			paragraphs = {
				{ explored = "site.vw.story_2", text = "An old marker stands among the trees." },
				{
					read = "pt.story_2",
					text = "The road named on the marker has vanished. Its name has outlasted the road itself.",
				},
			},
		},
	},

	-- Resolve each registry row only for subjects known to carry that tag.
	learnedKnowledge = {
		kind = { "kind.beast", "kind.person" },
		eco = { "eco.prey", "eco.predator", "eco.sentinel", "eco.domestic" },
		bond = { "bond.tameable", "bond.carrier", "bond.brawler" },
		trait = { "trait.mana_dense" },
		role = { "role.stealth" },
		form = { "form.observe" },
	},
}
