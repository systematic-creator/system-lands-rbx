--!strict
-- S3 test content in the starting cell (B029): a roofed hut you walk into, a lookout post and fixed nodes.
-- Coordinates are local tiles inside the cell.

return {
	cell = { 2, 6 },
	start = { 16.5, 16.5 },
	-- Outer wall rectangle and a two-tile door on the south side.
	hut = { x0 = 18, z0 = 4, x1 = 27, z1 = 12, door = { 22, 23 } },
	lookout = { id = "lookout.test", x = 8, z = 22 },
	nodes = {
		{ id = "t_oak", def = "node.tree", x = 10, z = 10 },
		{ id = "t_oak2", def = "node.tree", x = 13, z = 8 },
		{ id = "t_berries", def = "node.berry_bush", x = 12, z = 20 },
		{ id = "t_fiber", def = "node.fiber_plant", x = 20, z = 21 },
		{ id = "t_stone", def = "node.stone_deposit", x = 24, z = 23 },
	},
}
