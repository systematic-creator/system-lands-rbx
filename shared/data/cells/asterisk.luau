--!strict
-- Asterisk template (B071, spec 4.2): beds, workbench, notices and construction yard. Exact placement is new.

return {
	["16_6"] = {
		clear = { 2, 2, 29, 29 },
		props = {
			{ kind = "wall", x0 = 4, z0 = 3, x1 = 11, z1 = 3 },
			{ kind = "wall", x0 = 4, z0 = 4, x1 = 4, z1 = 8 },
			{ kind = "wall", x0 = 11, z0 = 4, x1 = 11, z1 = 8 },
			{ kind = "wall", x0 = 4, z0 = 9, x1 = 6, z1 = 9 },
			{ kind = "wall", x0 = 9, z0 = 9, x1 = 11, z1 = 9 },
			{ kind = "bed", x0 = 5, z0 = 5, x1 = 5, z1 = 6 },
			{ kind = "bed", x0 = 10, z0 = 5, x1 = 10, z1 = 6 },
			{ kind = "stall", x0 = 10, z0 = 21, x1 = 12, z1 = 21 },
			{ kind = "frame", x0 = 20, z0 = 24, x1 = 23, z1 = 24 },
			{ kind = "log", x0 = 20, z0 = 27, x1 = 22, z1 = 27 },
			{ kind = "tent", x0 = 25, z0 = 4, x1 = 27, z1 = 6 },
		},
		cover = {},
		points = {
			{
				id = "pt.workbench",
				kind = "station",
				label = "Workbench",
				x = 21,
				z = 10,
				look = "bench",
				station = "workbench",
			},
			{
				id = "pt.notices",
				kind = "notices",
				label = "Read the notices",
				x = 13,
				z = 13,
				look = "notices",
			},
			{
				id = "pt.training_post",
				kind = "examine",
				label = "Training post",
				x = 26,
				z = 22,
				look = "post",
				text = "A padded post for practicing strikes.",
			},
		},
		spots = {
			["npc.alis_merret"] = { 4.5, 13.5 },
			["npc.brenna_hollis"] = { 11.5, 20.5 },
			["npc.pell_durn"] = { 21.5, 23.5 },
			["npc.sava_assel"] = { 23.5, 11.5 },
			["npc.onessa_durn"] = { 25.5, 8.5 },
			["npc.corin_osk"] = { 9.5, 11.5 },
			["npc.esi_merret"] = { 6.5, 22.5 },
			gareth_wait = { 13.5, 19.5 },
		},
		nodes = {},
		roofs = { { x0 = 4, z0 = 3, x1 = 11, z1 = 9 } },
	},
} :: any
