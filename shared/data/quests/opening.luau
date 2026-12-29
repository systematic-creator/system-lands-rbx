--!strict
-- Opening and Valewood quests (B073, spec 4.6). "at" names where the step happens, for guidance.

local d: any = {}

d.relics = {
	notebook = "Tavi's notebook",
	whistle = "Carved whistle",
	box = "Record box",
	jar = "Seed jar",
}

d.list = {
	{
		id = "quest.vw.wake",
		name = "A Strange Morning",
		tags = { "errand.main", "role.exploration" },
		auto = true,
		steps = {
			{
				text = "Take the bundle in the clearing.",
				any = { "use:pt.bundle", "visit:loc.vw.asterisk" },
				at = "pt.bundle",
			},
			{
				text = "Walk east along the road.",
				any = { "use:pt.tracks_west", "visit:loc.vw.captors", "visit:loc.vw.asterisk" },
				at = "pt.tracks_west",
			},
		},
	},
	{
		id = "quest.vw.rescue",
		name = "The Hunter's Trail",
		tags = { "errand.main", "errand.parley", "role.stealth", "role.support", "role.combat" },
		auto = true,
		needs = { "done:quest.vw.wake" },
		steps = {
			{
				text = "Free the captive at the camp north of the road.",
				any = { "rescued" },
				at = "npc.gareth_ashwood",
			},
			{ text = "Hand Gareth any item from your pack.", any = { "gave_gareth" } },
		},
	},
	{
		id = "quest.vw.village",
		name = "Through Fenrahollow",
		tags = { "errand.main", "role.exploration" },
		auto = true,
		needs = { "near_village" },
		steps = {
			{
				text = "Survey the land from the overlook.",
				any = { "look:loc.vw.overlook", "visit:loc.vw.asterisk" },
				at = "look:loc.vw.overlook",
			},
			{
				text = "Find the tracks in Fenrahollow.",
				any = { "use:pt.tracks_east", "visit:loc.vw.asterisk" },
				at = "pt.tracks_east",
			},
		},
	},
	{
		id = "quest.vw.camp",
		name = "The First Camp",
		tags = { "errand.main", "role.support" },
		auto = true,
		needs = { "visit:loc.vw.first_camp" },
		steps = {
			{
				text = "Eat something at the campfire.",
				any = { "camp:eat", "visit:loc.vw.asterisk" },
				at = "pt.first_camp",
			},
			{
				text = "Treat a wound or make a bandage.",
				any = { "camp:treat", "visit:loc.vw.asterisk" },
				at = "pt.first_camp",
			},
			{
				text = "Rest by the fire.",
				any = { "camp:rest", "visit:loc.vw.asterisk" },
				at = "pt.first_camp",
			},
		},
	},
	{
		id = "quest.vw.tracks",
		name = "Tracks to the East",
		tags = { "errand.main", "role.exploration" },
		auto = true,
		needs = { "use:pt.tracks_east" },
		steps = {
			{
				text = "Follow the tracks east. Clear the fallen tree or take the side path.",
				any = { "east_of_tree", "visit:loc.vw.asterisk" },
				at = "pt.fallen_tree",
			},
		},
	},
	{
		id = "quest.vw.asterisk",
		name = "Asterisk under Construction",
		tags = { "errand.main", "errand.parley", "role.social" },
		auto = true,
		needs = { "visit:loc.vw.asterisk" },
		steps = {
			{
				text = "Talk to any resident of Asterisk.",
				any = { "met_resident" },
				at = "npc.brenna_hollis",
			},
			{ text = "Settle in. If Gareth is with you, take back your items.", any = { "settled" } },
		},
	},
	{
		id = "quest.vw.home_news",
		name = "News of the Survivors",
		tags = { "errand.main", "errand.parley", "role.social" },
		auto = true,
		needs = { "rescued", "done:quest.vw.asterisk" },
		steps = {
			{
				text = "Ask Tomas or Esi about the survivors, or read the notices.",
				any = { "news" },
				at = "pt.notices",
			},
		},
		reward = { rumor = "loc.vw.mossel_rest" },
	},
	{
		id = "quest.vw.home_sister",
		name = "Mossel Rest",
		tags = { "errand.main", "errand.parley", "role.social" },
		auto = true,
		needs = { "done:quest.vw.home_news" },
		steps = {
			{
				text = "Meet Lessa Ashwood at Mossel Rest.",
				any = { "met:npc.lessa_ashwood" },
				at = "npc.lessa_ashwood",
			},
		},
		reward = { relics = { "whistle" } },
	},
	{
		id = "quest.vw.home_relics",
		name = "What Fenrahollow Held",
		tags = { "errand.main", "errand.retrieve", "role.support", "role.social", "role.combat" },
		auto = true,
		needs = { "done:quest.vw.home_sister" },
		steps = {
			{
				text = "Recover Fenrahollow's keepsakes from the woodshed.",
				any = { "relics_back" },
				at = "npc.toren_kestil",
			},
		},
		reward = { relics = { "box", "jar" } },
	},
	{
		id = "quest.vw.home_again",
		name = "Home Again",
		tags = { "errand.main", "errand.supply", "role.support", "role.production" },
		auto = true,
		needs = { "done:quest.vw.home_relics" },
		steps = {
			{
				text = "Bring the record box to Lessa and choose a future.",
				any = { "future:rebuild", "future:settle" },
				at = "npc.lessa_ashwood",
			},
			{ text = "Deliver 4 wood to Lessa.", any = { "wood_delivered" }, at = "npc.lessa_ashwood" },
		},
		reward = { standing = { ["faction.hearth_council"] = 6 }, title = "title.homebringer" },
	},
	{
		id = "quest.vw.tavi",
		name = "Tavi's Lost Notes",
		tags = { "errand.side", "errand.retrieve", "role.exploration" },
		giver = "npc.tavi_orrel",
		steps = {
			{
				text = "Find Tavi's notebook at the stream south of the junction.",
				any = { "got:notebook" },
				at = "pt.notebook",
			},
			{ text = "Return the notebook to Tavi.", any = { "tavi_back" }, at = "npc.tavi_orrel" },
		},
	},
	{
		id = "quest.vw.shelves",
		name = "Shelves for the Outpost",
		tags = { "errand.side", "errand.supply", "role.production", "role.gathering" },
		giver = "npc.pell_durn",
		steps = {
			{ text = "Bring Pell 4 wood and 2 fiber.", any = { "shelves_done" }, at = "npc.pell_durn" },
		},
		reward = {
			items = { { "item.stone_axe", 1 } },
			standing = { ["faction.survey_guild"] = 2 },
			title = "title.mender_of_asterisk",
		},
	},
	{
		id = "quest.vw.road",
		name = "The Fallen Tree",
		tags = { "errand.side", "role.support" },
		giver = "npc.marn_vey",
		steps = {
			{
				text = "Clear the fallen tree on the side road.",
				any = { "use:pt.marn_tree" },
				at = "pt.marn_tree",
			},
		},
	},
	{
		id = "quest.vw.herbs",
		name = "Remedies for the Refugees",
		tags = { "errand.side", "errand.supply", "role.gathering", "role.support" },
		giver = "npc.yara_mossel",
		steps = { { text = "Bring Yara 3 field herbs.", any = { "herbs_done" }, at = "npc.yara_mossel" } },
	},
	{
		id = "quest.vw.farm",
		name = "The Orrel Fence",
		tags = { "errand.side", "errand.supply", "role.production" },
		giver = "npc.tomas_orrel",
		steps = {
			{
				text = "Fix the Orrel fence with 2 wood and 1 fiber.",
				any = { "fence:mend", "fence:gate" },
				at = "npc.tomas_orrel",
			},
		},
		reward = { items = { { "item.berries", 8 } }, rumor = "site.vw.cache_3" },
	},
	{
		id = "quest.vw.timber",
		name = "Timber from the Old Grove",
		tags = { "errand.side", "errand.supply", "errand.parley", "role.gathering", "role.social" },
		steps = {
			{
				text = "Gather 4 wood at the Old Grove, or carry the builders' request to Iven.",
				any = { "grove_wood", "timber_asked" },
				at = "loc.vw.old_grove",
			},
			{
				text = "Deliver 4 wood to Pell, or settle it with Iven.",
				any = { "timber_done", "timber_asked" },
				at = "npc.pell_durn",
			},
		},
		reward = { tallies = 20, standing = { ["faction.survey_guild"] = 6, ["faction.hearth_council"] = 6 } },
	},
	{
		id = "quest.vw.reformed",
		name = "Returning the Tools",
		tags = { "errand.side", "errand.parley", "role.social" },
		giver = "npc.toren_kestil",
		steps = { { text = "Go with Toren to Tomas Orrel.", any = { "amends" }, at = "npc.tomas_orrel" } },
		reward = { standing = { ["faction.hearth_council"] = 2 } },
	},
	{
		id = "quest.vw.leaves",
		name = "The Repeated Leaves",
		tags = { "errand.side", "role.exploration" },
		auto = true,
		needs = { "visit:site.vw.leaves" },
		steps = { { text = "Observe the falling leaves.", any = { "use:pt.leaves" }, at = "pt.leaves" } },
	},
}

return d
