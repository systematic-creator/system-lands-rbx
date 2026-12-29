--!strict
-- Code-driven animation clips (B144, D69). Each pose maps an R15 joint to
-- { rx, ry, rz } in degrees, optionally followed by an offset { ox, oy, oz } in studs.
-- Joints left out of a pose rest at zero. +rx swings a hanging limb forward and tips the torso back.
-- Gameplay asks for a clip by name; an uploaded animation under "anim_<name>" replaces it.

export type Pose = { [string]: { number } }
export type Key = { t: number, pose: Pose }
export type Clip = { len: number, loop: boolean?, hold: boolean?, keys: { Key } }

local clips: { [string]: Clip } = {
	idle = {
		len = 3,
		loop = true,
		keys = {
			{ t = 0, pose = { RightShoulder = { 0, 0, 4 }, LeftShoulder = { 0, 0, -4 } } },
			{
				t = 1.5,
				pose = {
					Waist = { 2, 0, 0 },
					Neck = { -2, 0, 0 },
					RightShoulder = { 2, 0, 7 },
					LeftShoulder = { 2, 0, -7 },
					RightElbow = { 6, 0, 0 },
					LeftElbow = { 6, 0, 0 },
				},
			},
			{ t = 3, pose = { RightShoulder = { 0, 0, 4 }, LeftShoulder = { 0, 0, -4 } } },
		},
	},
	walk = {
		len = 0.8,
		loop = true,
		keys = {
			{
				t = 0,
				pose = {
					Root = { 0, 0, 0, 0, -0.1, 0 },
					Waist = { -5, 6, 0 },
					Neck = { 3, -6, 0 },
					RightHip = { 30, 0, 0 },
					RightKnee = { -8, 0, 0 },
					LeftHip = { -25, 0, 0 },
					LeftKnee = { -25, 0, 0 },
					RightShoulder = { -28, 0, 4 },
					RightElbow = { 10, 0, 0 },
					LeftShoulder = { 28, 0, -4 },
					LeftElbow = { 25, 0, 0 },
				},
			},
			{
				t = 0.2,
				pose = {
					Root = { 0, 0, 0, 0, 0.05, 0 },
					Waist = { -5, 0, 0 },
					LeftHip = { 10, 0, 0 },
					LeftKnee = { -45, 0, 0 },
					RightKnee = { -5, 0, 0 },
					RightShoulder = { 0, 0, 4 },
					LeftShoulder = { 0, 0, -4 },
					RightElbow = { 15, 0, 0 },
					LeftElbow = { 15, 0, 0 },
				},
			},
			{
				t = 0.4,
				pose = {
					Root = { 0, 0, 0, 0, -0.1, 0 },
					Waist = { -5, -6, 0 },
					Neck = { 3, 6, 0 },
					LeftHip = { 30, 0, 0 },
					LeftKnee = { -8, 0, 0 },
					RightHip = { -25, 0, 0 },
					RightKnee = { -25, 0, 0 },
					LeftShoulder = { -28, 0, -4 },
					LeftElbow = { 10, 0, 0 },
					RightShoulder = { 28, 0, 4 },
					RightElbow = { 25, 0, 0 },
				},
			},
			{
				t = 0.6,
				pose = {
					Root = { 0, 0, 0, 0, 0.05, 0 },
					Waist = { -5, 0, 0 },
					RightHip = { 10, 0, 0 },
					RightKnee = { -45, 0, 0 },
					LeftKnee = { -5, 0, 0 },
					LeftShoulder = { 0, 0, -4 },
					RightShoulder = { 0, 0, 4 },
					LeftElbow = { 15, 0, 0 },
					RightElbow = { 15, 0, 0 },
				},
			},
			{
				t = 0.8,
				pose = {
					Root = { 0, 0, 0, 0, -0.1, 0 },
					Waist = { -5, 6, 0 },
					Neck = { 3, -6, 0 },
					RightHip = { 30, 0, 0 },
					RightKnee = { -8, 0, 0 },
					LeftHip = { -25, 0, 0 },
					LeftKnee = { -25, 0, 0 },
					RightShoulder = { -28, 0, 4 },
					RightElbow = { 10, 0, 0 },
					LeftShoulder = { 28, 0, -4 },
					LeftElbow = { 25, 0, 0 },
				},
			},
		},
	},
	attack = {
		len = 1,
		keys = {
			{ t = 0, pose = { RightShoulder = { 0, 0, 4 }, LeftShoulder = { 0, 0, -4 } } },
			{
				t = 0.6,
				pose = {
					Waist = { 8, -30, 0 },
					RightShoulder = { 150, 0, 15 },
					RightElbow = { 40, 0, 0 },
					LeftShoulder = { 40, 0, -10 },
					LeftElbow = { 50, 0, 0 },
					LeftHip = { 15, 0, 0 },
					RightHip = { -12, 0, 0 },
				},
			},
			{
				t = 0.85,
				pose = {
					Waist = { -18, 30, 0 },
					RightShoulder = { 50, 0, -15 },
					RightElbow = { 5, 0, 0 },
					LeftShoulder = { -25, 0, -10 },
					LeftHip = { 25, 0, 0 },
					LeftKnee = { -20, 0, 0 },
					RightHip = { -20, 0, 0 },
				},
			},
			{ t = 1, pose = { RightShoulder = { 0, 0, 4 }, LeftShoulder = { 0, 0, -4 } } },
		},
	},
	skill = {
		len = 1,
		keys = {
			{ t = 0, pose = { RightShoulder = { 0, 0, 4 }, LeftShoulder = { 0, 0, -4 } } },
			{
				t = 0.6,
				pose = {
					Waist = { 10, 0, 0 },
					Neck = { 10, 0, 0 },
					RightShoulder = { 160, 0, 20 },
					LeftShoulder = { 160, 0, -20 },
					RightElbow = { 20, 0, 0 },
					LeftElbow = { 20, 0, 0 },
				},
			},
			{
				t = 0.85,
				pose = { Waist = { -15, 0, 0 }, RightShoulder = { 90, 0, 5 }, LeftShoulder = { 90, 0, -5 } },
			},
			{ t = 1, pose = { RightShoulder = { 0, 0, 4 }, LeftShoulder = { 0, 0, -4 } } },
		},
	},
	dodge = {
		len = 0.4,
		keys = {
			{ t = 0, pose = { RightShoulder = { 0, 0, 4 }, LeftShoulder = { 0, 0, -4 } } },
			{
				t = 0.12,
				pose = {
					Root = { 0, 0, 0, 0, -0.6, 0 },
					Waist = { -30, 0, 0 },
					Neck = { 20, 0, 0 },
					RightHip = { 50, 0, 0 },
					LeftHip = { 50, 0, 0 },
					RightKnee = { -70, 0, 0 },
					LeftKnee = { -70, 0, 0 },
					RightAnkle = { 20, 0, 0 },
					LeftAnkle = { 20, 0, 0 },
					RightShoulder = { -35, 0, 20 },
					LeftShoulder = { -35, 0, -20 },
				},
			},
			{
				t = 0.28,
				pose = {
					Root = { 0, 0, 0, 0, -0.5, 0 },
					Waist = { -25, 0, 0 },
					Neck = { 15, 0, 0 },
					RightHip = { 45, 0, 0 },
					LeftHip = { 45, 0, 0 },
					RightKnee = { -60, 0, 0 },
					LeftKnee = { -60, 0, 0 },
					RightAnkle = { 15, 0, 0 },
					LeftAnkle = { 15, 0, 0 },
					RightShoulder = { -30, 0, 20 },
					LeftShoulder = { -30, 0, -20 },
				},
			},
			{ t = 0.4, pose = { RightShoulder = { 0, 0, 4 }, LeftShoulder = { 0, 0, -4 } } },
		},
	},
	knockout = {
		len = 0.5,
		hold = true,
		keys = {
			{ t = 0, pose = { RightShoulder = { 0, 0, 4 }, LeftShoulder = { 0, 0, -4 } } },
			{
				t = 0.25,
				pose = {
					Root = { 40, 0, 0, 0, -1, 0 },
					Neck = { -20, 0, 0 },
					RightKnee = { -40, 0, 0 },
					LeftKnee = { -40, 0, 0 },
				},
			},
			{
				t = 0.5,
				pose = {
					Root = { 90, 0, 0, 0, -1.95, 0 },
					Neck = { -5, 25, 0 },
					RightShoulder = { 0, 0, 25 },
					LeftShoulder = { 0, 0, -25 },
					RightHip = { 0, 0, 8 },
					LeftHip = { 0, 0, -8 },
					RightKnee = { -10, 0, 0 },
				},
			},
		},
	},
	carry = {
		len = 1.2,
		loop = true,
		keys = {
			{
				t = 0,
				pose = {
					Root = { 0, 0, 0, 0, -0.1, 0 },
					Waist = { -5, 6, 0 },
					Neck = { 3, -6, 0 },
					RightHip = { 30, 0, 0 },
					RightKnee = { -8, 0, 0 },
					LeftHip = { -25, 0, 0 },
					LeftKnee = { -25, 0, 0 },
					RightShoulder = { 60, 0, 8 },
					RightElbow = { 40, 0, 0 },
					LeftShoulder = { 60, 0, -8 },
					LeftElbow = { 40, 0, 0 },
				},
			},
			{
				t = 0.3,
				pose = {
					Root = { 0, 0, 0, 0, 0.05, 0 },
					Waist = { -5, 0, 0 },
					LeftHip = { 10, 0, 0 },
					LeftKnee = { -45, 0, 0 },
					RightKnee = { -5, 0, 0 },
					RightShoulder = { 60, 0, 8 },
					LeftShoulder = { 60, 0, -8 },
					RightElbow = { 40, 0, 0 },
					LeftElbow = { 40, 0, 0 },
				},
			},
			{
				t = 0.6,
				pose = {
					Root = { 0, 0, 0, 0, -0.1, 0 },
					Waist = { -5, -6, 0 },
					Neck = { 3, 6, 0 },
					LeftHip = { 30, 0, 0 },
					LeftKnee = { -8, 0, 0 },
					RightHip = { -25, 0, 0 },
					RightKnee = { -25, 0, 0 },
					LeftShoulder = { 60, 0, -8 },
					LeftElbow = { 40, 0, 0 },
					RightShoulder = { 60, 0, 8 },
					RightElbow = { 40, 0, 0 },
				},
			},
			{
				t = 0.9,
				pose = {
					Root = { 0, 0, 0, 0, 0.05, 0 },
					Waist = { -5, 0, 0 },
					RightHip = { 10, 0, 0 },
					RightKnee = { -45, 0, 0 },
					LeftKnee = { -5, 0, 0 },
					LeftShoulder = { 60, 0, -8 },
					RightShoulder = { 60, 0, 8 },
					LeftElbow = { 40, 0, 0 },
					RightElbow = { 40, 0, 0 },
				},
			},
			{
				t = 1.2,
				pose = {
					Root = { 0, 0, 0, 0, -0.1, 0 },
					Waist = { -5, 6, 0 },
					Neck = { 3, -6, 0 },
					RightHip = { 30, 0, 0 },
					RightKnee = { -8, 0, 0 },
					LeftHip = { -25, 0, 0 },
					LeftKnee = { -25, 0, 0 },
					RightShoulder = { 60, 0, 8 },
					RightElbow = { 40, 0, 0 },
					LeftShoulder = { 60, 0, -8 },
					LeftElbow = { 40, 0, 0 },
				},
			},
		},
	},
	carry_idle = {
		len = 3,
		loop = true,
		keys = {
			{
				t = 0,
				pose = {
					RightShoulder = { 60, 0, 8 },
					LeftShoulder = { 60, 0, -8 },
					RightElbow = { 40, 0, 0 },
					LeftElbow = { 40, 0, 0 },
					Waist = { 5, 0, 0 },
				},
			},
			{
				t = 1.5,
				pose = {
					RightShoulder = { 60, 0, 8 },
					LeftShoulder = { 60, 0, -8 },
					RightElbow = { 40, 0, 0 },
					LeftElbow = { 40, 0, 0 },
					Waist = { 7, 0, 0 },
				},
			},
			{
				t = 3,
				pose = {
					RightShoulder = { 60, 0, 8 },
					LeftShoulder = { 60, 0, -8 },
					RightElbow = { 40, 0, 0 },
					LeftElbow = { 40, 0, 0 },
					Waist = { 5, 0, 0 },
				},
			},
		},
	},
	carried = {
		len = 1,
		hold = true,
		keys = {
			{
				t = 0,
				pose = {
					Root = { 90, 0, 90, 0, 0.6, -1.4 },
					Neck = { 15, 0, 0 },
					RightHip = { -35, 0, 0 },
					LeftHip = { -35, 0, 0 },
					RightKnee = { -30, 0, 0 },
					LeftKnee = { -30, 0, 0 },
					RightShoulder = { -30, 0, 15 },
					LeftShoulder = { -30, 0, -15 },
				},
			},
			{
				t = 1,
				pose = {
					Root = { 90, 0, 90, 0, 0.6, -1.4 },
					Neck = { 15, 0, 0 },
					RightHip = { -35, 0, 0 },
					LeftHip = { -35, 0, 0 },
					RightKnee = { -30, 0, 0 },
					LeftKnee = { -30, 0, 0 },
					RightShoulder = { -30, 0, 15 },
					LeftShoulder = { -30, 0, -15 },
				},
			},
		},
	},
}

return clips
