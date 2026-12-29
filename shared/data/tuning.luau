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
}

return table.freeze(tuning)
