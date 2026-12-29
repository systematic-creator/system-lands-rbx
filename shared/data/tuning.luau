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
}

return table.freeze(tuning)
