--!strict
-- Dialogue for the opening and Valewood quests (B073, spec 4.6). Wording is new.
-- Conditions ("when") and effects ("act") are read by shared/sim/quests_bind.luau.

local d: any = {
	["npc.gareth_ashwood"] = {
		entry = {
			{ when = { lacks = "rescued" }, node = "bound" },
			{ when = { party = "npc.gareth_ashwood" }, node = "along" },
		},
		bound = {
			text = "Keep your voice down. I'm Gareth Ashwood. Cut these ropes and I'll come with you.",
			options = { { label = "Untie him.", act = { call = "rescue" } }, { label = "Goodbye." } },
		},
		along = {
			text = "I owe you one. Hand me something useful from your pack, if you can spare it.",
			options = {
				{ label = "What happened here?", next = "self", gain = true },
				{
					label = "Take back my items and part ways here.",
					when = { has = "visit:loc.vw.asterisk" },
					act = { call = "part" },
				},
				{ label = "Goodbye." },
			},
		},
		start = { text = "Good to see you. Any word of my people?", options = { { label = "Goodbye." } } },
		self = {
			text = "Barkcutters burned Fenrahollow when we refused their toll. My sister Lessa got some of us out. I don't know where.",
			options = { { label = "Goodbye." } },
		},
	},
	["npc.tavi_orrel"] = {
		start = {
			text = "Oh! Hello. I'm Tavi. I collect things along this road.",
			options = {
				{
					label = "You look worried.",
					when = { can = "quest.vw.tavi" },
					act = { offer = "quest.vw.tavi" },
					next = "offer_tavi",
				},
				{
					label = "I found your notebook.",
					when = { active = "quest.vw.tavi", relic = "notebook" },
					act = { drop = "notebook", fact = "tavi_back" },
					next = "back",
				},
				{ label = "Tell me about yourself.", next = "self", gain = true },
				{ label = "Goodbye." },
			},
		},
		offer_tavi = {
			text = "I dropped my notebook by the hollow root, at the stream just south of here.",
			options = {
				{ label = "I'll do it.", act = { accept = "quest.vw.tavi" }, next = "taken" },
				{ label = "Not now.", act = { decline = "quest.vw.tavi" } },
			},
		},
		taken = { text = "Wonderful! Look beside the big root.", options = { { label = "Goodbye." } } },
		back = {
			text = "My notes! Thank you. I'd be glad to travel with you.",
			options = { { label = "Goodbye." } },
		},
		self = {
			text = "My cousins Tomas and Edda farm further east. I write down everything odd I see.",
			options = { { label = "Goodbye." } },
		},
	},
	["npc.marn_vey"] = {
		start = {
			text = "Marn Vey. Used to keep a gate. Now I keep this road.",
			options = {
				{
					label = "Need a hand?",
					when = { can = "quest.vw.road" },
					act = { offer = "quest.vw.road" },
					next = "offer_road",
				},
				{ label = "Why leave the guard?", next = "self", gain = true },
				{ label = "Goodbye." },
			},
		},
		offer_road = {
			text = "That tree came down across the side road. Help me clear it.",
			options = {
				{ label = "I'll do it.", act = { accept = "quest.vw.road" }, next = "taken" },
				{ label = "Not now.", act = { decline = "quest.vw.road" } },
			},
		},
		taken = { text = "Good. It's just there.", options = { { label = "Goodbye." } } },
		self = {
			text = "Too many captains who wouldn't turn back when a fight was lost.",
			options = { { label = "Goodbye." } },
		},
	},
	["npc.sava_assel"] = {
		start = {
			text = "Hi! I'm Sava. I help Pell with the building.",
			options = {
				{ label = "Do you like it here?", next = "self", gain = true },
				{ label = "Goodbye." },
			},
		},
		self = {
			text = "The work's fine. I just want to see something beyond this outpost.",
			options = { { label = "Goodbye." } },
		},
	},
	["npc.toren_kestil"] = {
		entry = { { when = { active = "quest.vw.home_relics" }, node = "guard" } },
		start = {
			text = "Toren. Don't mind me.",
			options = {
				{
					label = "Is something on your mind?",
					when = { can = "quest.vw.reformed", either = { "done:quest.vw.home_relics", "arc_idle" } },
					act = { offer = "quest.vw.reformed" },
					next = "offer_reformed",
				},
				{ label = "Who are you?", next = "self", gain = true },
				{ label = "Goodbye." },
			},
		},
		guard = {
			text = "Stop there. I'm Toren. What the band left in this shed is mine to watch.",
			options = {
				{
					label = "Show him the carved whistle.",
					when = { relic = "whistle" },
					act = { fact = "relics_back" },
					next = "yield",
				},
				{
					label = "Give him 3 bandages.",
					when = { items = { ["item.bandage"] = 3 } },
					act = { take = { ["item.bandage"] = 3 }, fact = "relics_back" },
					next = "yield",
				},
				{ label = "Take them by force.", act = { call = "fight_toren" } },
				{ label = "Goodbye." },
			},
		},
		yield = {
			text = "...All right. Take the box and the seed jar. They belong with Fenrahollow's people.",
			options = { { label = "Goodbye." } },
		},
		offer_reformed = {
			text = "I took an axe from Tomas Orrel back when I ran with the band. Walk with me while I return it?",
			options = {
				{ label = "I'll do it.", act = { accept = "quest.vw.reformed" }, next = "taken" },
				{ label = "Not now.", act = { decline = "quest.vw.reformed" } },
			},
		},
		taken = { text = "Lead the way to the farm.", options = { { label = "Goodbye." } } },
		self = {
			text = "I ran with the Barkcutters. I walked away after Fenrahollow.",
			options = { { label = "Goodbye." } },
		},
	},
	["npc.rian_assel"] = {
		start = {
			text = "Rian Assel, at your service. My cart's resting, and so am I.",
			options = { { label = "How's trade?", next = "self", gain = true }, { label = "Goodbye." } },
		},
		self = {
			text = "Thin. I owe Brenna Hollis 25 tallies, and it weighs on me.",
			options = { { label = "Goodbye." } },
		},
	},
	["npc.yara_mossel"] = {
		start = {
			text = "I'm Yara. I look after the remedies here.",
			options = {
				{
					label = "Can I help?",
					when = { can = "quest.vw.herbs" },
					act = { offer = "quest.vw.herbs" },
					next = "offer_herbs",
				},
				{
					label = "Here are 3 herbs. I'll take poultices.",
					when = {
						active = "quest.vw.herbs",
						items = { ["item.field_herb"] = 3 },
						hasItem = "item.herbal_poultice",
					},
					act = {
						take = { ["item.field_herb"] = 3 },
						give = { ["item.herbal_poultice"] = 2 },
						fact = "herbs_done",
					},
					next = "thanks",
				},
				{
					label = "Here are 3 herbs. I'll take 15 tallies.",
					when = { active = "quest.vw.herbs", items = { ["item.field_herb"] = 3 } },
					act = { take = { ["item.field_herb"] = 3 }, earn = 15, fact = "herbs_done" },
					next = "thanks",
				},
				{ label = "How are the refugees?", next = "self", gain = true },
				{ label = "Goodbye." },
			},
		},
		offer_herbs = {
			text = "We're short of field herbs. Three would do. They grow in meadows and along the river.",
			options = {
				{ label = "I'll do it.", act = { accept = "quest.vw.herbs" }, next = "taken" },
				{ label = "Not now.", act = { decline = "quest.vw.herbs" } },
			},
		},
		taken = { text = "Thank you. I'll be here.", options = { { label = "Goodbye." } } },
		thanks = {
			text = "These will help a great deal. If you need a healer for a day, ask.",
			options = { { label = "Goodbye." } },
		},
		self = { text = "Tired and frightened, but healing.", options = { { label = "Goodbye." } } },
	},
	["npc.pell_durn"] = {
		start = {
			text = "Pell Durn. Mind the timber.",
			options = {
				{
					label = "Anything I can do?",
					when = { can = "quest.vw.shelves" },
					act = { offer = "quest.vw.shelves" },
					next = "offer_shelves",
				},
				{
					label = "Here's 4 wood and 2 fiber.",
					when = { active = "quest.vw.shelves", items = { ["item.wood"] = 4, ["item.fiber"] = 2 } },
					act = { take = { ["item.wood"] = 4, ["item.fiber"] = 2 }, fact = "shelves_done" },
					next = "thanks",
				},
				{
					label = "Here's 4 wood from the Old Grove.",
					when = { active = "quest.vw.timber", has = "grove_wood", items = { ["item.wood"] = 4 } },
					act = { take = { ["item.wood"] = 4 }, fact = "timber_done" },
					next = "thanks",
				},
				{ label = "How is Sava getting on?", act = { know = "wander" }, gain = true, next = "sava" },
				{ label = "Goodbye." },
			},
		},
		offer_shelves = {
			text = "The outpost needs shelves. Bring 4 wood and 2 fiber and I'll spare you a stone axe.",
			options = {
				{ label = "I'll do it.", act = { accept = "quest.vw.shelves" }, next = "taken" },
				{ label = "Not now.", act = { decline = "quest.vw.shelves" } },
			},
		},
		taken = { text = "Get to it, then.", options = { { label = "Goodbye." } } },
		thanks = { text = "That'll do nicely.", options = { { label = "Goodbye." } } },
		sava = {
			text = "Good hands, restless feet. Sava wants to see more than this outpost.",
			options = { { label = "Goodbye." } },
		},
	},
	["npc.onessa_durn"] = {
		start = {
			text = "Onessa Durn, Survey Guild. We're mapping Valewood.",
			options = {
				{ label = "Found anything interesting?", next = "self", gain = true },
				{ label = "Goodbye." },
			},
		},
		self = {
			text = "Old Concord stonework to the southwest. We haven't the people to survey it yet.",
			options = { { label = "Goodbye." } },
		},
	},
	["npc.alis_merret"] = {
		start = {
			text = "Alis Merret. I keep order here.",
			options = {
				{
					label = "What's this about a missing hunter?",
					when = { lacks = "rescued" },
					act = { rumor = "loc.vw.captors", fact = "done:quest.vw.wake" },
					next = "hunter",
				},
				{
					label = "Could you show me how to fight?",
					when = { lacks = "fought" },
					act = { call = "practice" },
				},
				{
					label = "Know anyone looking for work?",
					act = { know = "retreat" },
					gain = true,
					next = "marn",
				},
				{ label = "Goodbye." },
			},
		},
		hunter = {
			text = "A hunter named Gareth Ashwood was taken to a camp west of Fenrahollow, just north of the road. I've marked it on your map.",
			options = { { label = "Goodbye." } },
		},
		marn = {
			text = "Marn Vey, down the side road. Tell Marn you'll pull back from a hopeless fight and you'll be heard.",
			options = { { label = "Goodbye." } },
		},
	},
	["npc.esi_merret"] = {
		start = {
			text = "Esi Merret. I drive the caravans.",
			options = {
				{
					label = "Where did the Fenrahollow survivors go?",
					when = { active = "quest.vw.home_news" },
					act = { fact = "news" },
					next = "news",
				},
				{ label = "How are the roads?", next = "self", gain = true },
				{ label = "Goodbye." },
			},
		},
		news = {
			text = "Most of them went to Mossel Rest, northwest of Asterisk. Lessa Ashwood leads them.",
			options = { { label = "Goodbye." } },
		},
		self = {
			text = "Quiet mostly. Watch for cut branches by the waymarks. Barkcutters mark their ground.",
			options = { { label = "Goodbye." } },
		},
	},
	["npc.tomas_orrel"] = {
		start = {
			text = "Tomas Orrel. Stay off the crops.",
			options = {
				{
					label = "Where did the Fenrahollow survivors go?",
					when = { active = "quest.vw.home_news" },
					act = { fact = "news" },
					next = "news",
				},
				{
					label = "Trouble on the farm?",
					when = { can = "quest.vw.farm" },
					act = { offer = "quest.vw.farm" },
					next = "offer_farm",
				},
				{
					label = "Mend the fence (2 wood, 1 fiber).",
					when = { active = "quest.vw.farm", items = { ["item.wood"] = 2, ["item.fiber"] = 1 } },
					act = { take = { ["item.wood"] = 2, ["item.fiber"] = 1 }, fact = "fence:mend" },
					next = "thanks",
				},
				{
					label = "Add a deer gate (2 wood, 1 fiber).",
					when = { active = "quest.vw.farm", items = { ["item.wood"] = 2, ["item.fiber"] = 1 } },
					act = { take = { ["item.wood"] = 2, ["item.fiber"] = 1 }, fact = "fence:gate" },
					next = "thanks",
				},
				{
					label = "Toren has something of yours.",
					when = { active = "quest.vw.reformed" },
					next = "amends",
				},
				{ label = "How long have you farmed here?", next = "self", gain = true },
				{ label = "Goodbye." },
			},
		},
		news = {
			text = "Most of them went to Mossel Rest, northwest of Asterisk. Lessa Ashwood leads them.",
			options = { { label = "Goodbye." } },
		},
		offer_farm = {
			text = "The fence is down. Bring 2 wood and 1 fiber.",
			options = {
				{ label = "I'll do it.", act = { accept = "quest.vw.farm" }, next = "taken" },
				{ label = "Not now.", act = { decline = "quest.vw.farm" } },
			},
		},
		taken = { text = "Hurry, before the sheep wander.", options = { { label = "Goodbye." } } },
		thanks = {
			text = "Good work. Take some berries. And there's an old cache southeast of here, if you care to look.",
			options = { { label = "Goodbye." } },
		},
		amends = {
			text = "I know that face. What's he doing on my land?",
			options = {
				{
					label = "He came to return your axe. I vouch for him.",
					act = { fact = "amends" },
					next = "forgiven",
				},
				{ label = "Let Toren speak for himself.", act = { fact = "amends" }, next = "forgiven" },
			},
		},
		forgiven = {
			text = "...That's my axe, all right. Takes some nerve to bring it back. We're square.",
			options = { { label = "Goodbye." } },
		},
		self = {
			text = "All my life. These fields are older than any outpost.",
			options = { { label = "Goodbye." } },
		},
	},
	["npc.edda_orrel"] = {
		start = {
			text = "Edda Orrel. I keep the seeds.",
			options = {
				{ label = "Do you know these woods?", next = "self", gain = true },
				{ label = "Goodbye." },
			},
		},
		self = {
			text = "Every path near the farm. I can guide you for a day if you need it.",
			options = { { label = "Goodbye." } },
		},
	},
	["npc.halen_mossel"] = {
		start = {
			text = "Welcome to Mossel Rest. I'm Halen Mossel, and I speak for the Hearth Council.",
			options = {
				{ label = "What does the Council do?", next = "self", gain = true },
				{ label = "Goodbye." },
			},
		},
		self = {
			text = "We settle disputes and share what we have. Our customs were old long before the surveyors came.",
			options = { { label = "Goodbye." } },
		},
	},
	["npc.iven_alder"] = {
		start = {
			text = "I am Iven Alder of the Reedbank Circle. These are our grounds.",
			options = {
				{
					label = "Is there trouble over the Old Grove?",
					when = { can = "quest.vw.timber" },
					act = { offer = "quest.vw.timber" },
					next = "offer_timber",
				},
				{
					label = "The builders ask for timber. Can we agree?",
					when = { active = "quest.vw.timber" },
					act = { fact = "timber_asked" },
					next = "agreed",
				},
				{ label = "Tell me about your people.", next = "self", gain = true },
				{ label = "Goodbye." },
			},
		},
		offer_timber = {
			text = "The builders want wood. Take only what has already fallen in the Old Grove, or bring me their request.",
			options = {
				{ label = "I'll do it.", act = { accept = "quest.vw.timber" }, next = "taken" },
				{ label = "Not now.", act = { decline = "quest.vw.timber" } },
			},
		},
		taken = { text = "Go carefully.", options = { { label = "Goodbye." } } },
		agreed = {
			text = "Fallen wood only, and no axe on a living trunk. Tell them that, and we have peace.",
			options = { { label = "Goodbye." } },
		},
		self = {
			text = "Outsiders say these lands were rediscovered. We never lost them. Some families here recall Concord ancestors; others have none.",
			options = { { label = "Goodbye." } },
		},
	},
	["npc.lessa_ashwood"] = {
		entry = { { when = { active = "quest.vw.home_again", lacks = "future" }, node = "future" } },
		start = {
			text = "I'm Lessa Ashwood. I look after the people from Fenrahollow.",
			options = {
				{
					label = "Here's 4 wood for your people.",
					when = { active = "quest.vw.home_again", has = "future", items = { ["item.wood"] = 4 } },
					act = { take = { ["item.wood"] = 4 }, fact = "wood_delivered" },
					next = "home",
				},
				{ label = "How are your people holding up?", next = "self", gain = true },
				{ label = "Goodbye." },
			},
		},
		future = {
			text = "Our records, and our seed! Thank you. Now we must choose. What would you do?",
			options = {
				{
					label = "Rebuild Fenrahollow.",
					act = { drop = "box", fact = { "future", "future:rebuild" } },
					next = "wood",
				},
				{
					label = "Settle here at Mossel Rest.",
					act = { drop = "box", fact = { "future", "future:settle" } },
					next = "wood",
				},
			},
		},
		wood = {
			text = "Then that's our road. We'll need 4 wood to begin.",
			options = { { label = "Goodbye." } },
		},
		home = {
			text = "You've given us a home again. Gareth is free to travel with you, if you'll have him.",
			options = { { label = "Goodbye." } },
		},
		self = {
			text = "Day by day. Toren, who left the band, guards what we left in the old woodshed.",
			options = { { label = "Goodbye." } },
		},
	},
	["npc.brenna_hollis"] = {
		start = {
			text = "Welcome. Brenna Hollis. Need supplies for the road?",
			options = {
				{ label = "Let's trade.", act = { call = "trade" } },
				{ label = "How is business?", next = "self", gain = true },
				{ label = "Goodbye." },
			},
		},
		self = {
			text = "Busy, with Asterisk going up. Wood and stone never sit long.",
			options = { { label = "Goodbye." } },
		},
	},
	["npc.corin_osk"] = {
		start = {
			text = "Corin Osk. Sit if you're hurt.",
			options = { { label = "Busy days?", next = "self", gain = true }, { label = "Goodbye." } },
		},
		self = {
			text = "Builders and splinters, mostly. Carry a bandage when you travel.",
			options = { { label = "Goodbye." } },
		},
	},
	["pt.notices"] = {
		start = {
			text = "Notices pinned up for travelers.",
			options = {
				{
					label = "Read: Survivors of Fenrahollow",
					when = { active = "quest.vw.home_news" },
					act = { fact = "news" },
					next = "news",
				},
				{
					label = "Read: Timber wanted",
					when = { can = "quest.vw.timber" },
					act = { offer = "quest.vw.timber" },
					next = "offer_timber",
				},
				{
					label = "Read: A missing hunter",
					when = { lacks = "rescued" },
					act = { rumor = "loc.vw.captors" },
					next = "hunter",
				},
				{ label = "Goodbye." },
			},
		},
		news = {
			text = "Most of them went to Mossel Rest, northwest of Asterisk. Lessa Ashwood leads them.",
			options = { { label = "Goodbye." } },
		},
		offer_timber = {
			text = "Timber wanted. Gather 4 wood at the Old Grove for Pell, or take our request to Iven Alder at Reedbank. 20 tallies.",
			options = {
				{ label = "I'll do it.", act = { accept = "quest.vw.timber" }, next = "taken" },
				{ label = "Not now.", act = { decline = "quest.vw.timber" } },
			},
		},
		taken = { text = "You note the request in your journal.", options = { { label = "Goodbye." } } },
		hunter = {
			text = "Gareth Ashwood was last seen held at a camp west of Fenrahollow.",
			options = { { label = "Goodbye." } },
		},
	},
}

return d
