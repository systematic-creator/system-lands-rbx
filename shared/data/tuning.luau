--!strict
-- Testing defaults from the first-loop spec (section 7.2 and 5.2). Tunable in testing, not owner decisions.

local tuning: { [string]: number | string | boolean } = {
	-- World scale: 4 studs per tile; Valewood is 20 x 12 cells of 32 x 32 tiles (spec 3.3).
	studs_per_tile = 4,
	cell_tiles = 32,
	valewood_cells_x = 20,
	valewood_cells_z = 12,

	-- Simulation step (spec 5.2).
	fixed_step_hz = 10,

	-- Movement (spec 3.3).
	walk_tiles_per_second = 3,
	sprint_multiplier = 1.4,

	-- Devices and frame rate (spec 5.4).
	phone_target_fps = 30,
	xbox_target_fps = 60,

	-- Remote commands are rate-limited to 20 per second (spec 5.2).
	remote_commands_per_second = 20,

	-- Clock (spec 3.2, 2.4). Day, season and year lengths are fixed.
	day_seconds = 1200,
	season_days = 14,
	start_hour = 7,
	dawn_hour = 5,
	day_hour = 6,
	dusk_hour = 19,
	night_hour = 20,
	speed_fast = 2,
	speed_fastest = 5,
	speed_test = 10,
	test_build = true,

	-- Terrain and movement (spec 3.3).
	offroad_cost = 1.35,
	sneak_multiplier = 0.5,

	-- Party, orders and following (spec 3.8).
	party_max_people = 3,
	order_queue_max = 4,
	follow_repath_seconds = 5,
	follow_rejoin_seconds = 15,
	-- Build defaults not given by the spec.
	follow_spacing = 1.5,
	follow_slack = 1.0,
	group_spread = 1.5,
	order_stuck_seconds = 5,

	-- Cameras (spec 3.8, 5.4).
	camera_blend_seconds = 0.35,
	topdown_tiles_default = 16,
	topdown_tiles_min = 9,
	topdown_tiles_max = 26,
	topdown_pan_limit = 24,

	-- Inventory and load (spec 3.3, 3.13).
	carry_base = 30,
	carry_min = 20,
	carry_per_str = 2,
	load_light = 0.75,
	load_heavy = 1.0,
	load_max = 1.25,
	load_heavy_speed = 0.85,
	load_over_speed = 0.6,
	stack_default = 20,
	stack_arrows = 50,
	pile_stacks = 4,
	durability_max = 40,
	trait_value_multiplier = 1.5,
	trait_world_cap = 200,
	ledger_tx_keep = 64,

	-- Saves (spec 3.17, 5.3).
	save_slots = 3,
	autosave_seconds = 180,
	event_save_coalesce = 15,
	backup_every = 3,
	lock_lease_seconds = 600,
	lock_renew_seconds = 180,
	save_target_bytes = 200000,
	save_inline_limit = 400000,

	-- World generation and trees (spec 3.13).
	tree_old_chance = 0.2,
	tree_old_chance_grove = 0.8,
	tree_ancient_chance = 0.5,
	tree_dense_chance = 0.02,
	tree_dense_chance_ancient = 0.15,
	tree_old_charges = 8,
	tree_regrow_days = 7,
	plant_regrow_per_day = 2,

	-- Discovery, streaming and pathing (spec 3.3, 5.2).
	lookout_radius = 2,
	party_split_cells = 3,
	stream_full_radius = 1,
	stream_reduced_radius = 2,
	-- Build defaults not given by the spec.
	stream_unload_margin = 1,
	path_max_nodes = 6000,
	path_nodes_per_step = 1500,
	interact_range = 2.5,
}

return table.freeze(tuning)
