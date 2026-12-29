--!strict
-- The captor at the captors' camp and the opening stealth lesson (B125, spec 3.7 and 4.6).
-- Patrol timings inside the 30 s period are new.

local r: any = {}
r.ID = "captor_f"
r.GROUP = "captors"
r.PRICE = 5
r.NEAR = 20 -- tiles from the camp centre at which the lesson starts

-- One 30 s round. "a" is the far post, "b" the post by Gareth. The 10 s at "a" is the gap.
r.patrol = {
	{ at = "b", secs = 8, face = { 1, 0 } },
	{ from = "b", to = "a", secs = 6 },
	{ at = "a", secs = 10, face = { -1, 0 }, gap = true },
	{ from = "a", to = "b", secs = 6 },
}

r.parley = '"Five tallies and the hunter walks. Or come closer and we settle it another way."'

r.lessons = {
	{
		id = "sneak",
		title = "Sneaking past",
		text = "A captor patrols this camp. Sneak to move quietly.",
		touch = "A captor patrols here. Tap Sneak to move quietly.",
		pad = "A captor patrols here. Hold RT and press X to sneak.",
	},
	{
		id = "cover",
		title = "Soft cover",
		text = "Brush hides you while you sneak or stand still. Wait in the brush south of the patrol path.",
	},
	{
		id = "meter",
		title = "Being noticed",
		text = "The meter over a watcher fills while they notice you. Slip across while the captor waits at the west end.",
	},
	{
		id = "distract",
		title = "Distractions",
		text = "Orders > Distract tosses a pebble. Watchers walk over to look.",
	},
	{
		id = "knockout",
		title = "Knockouts",
		text = "Optional: sneak up behind the captor to knock them out.",
	},
	{
		id = "ambush",
		title = "Planning an ambush",
		text = "Optional: Orders > Ambush plans a surprise attack. The sign by the road lets you pay instead.",
	},
}
r.SHOW = 8 -- seconds each lesson stays up

return r
