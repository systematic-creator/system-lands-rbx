--!strict
-- The R15 layout (B143, D69): 15 body parts, their joints and the looks applied to them.
-- Units are studs from the ground, facing -z. The character's right is +x.

export type Piece = {
	name: string,
	w: number,
	h: number,
	d: number,
	x: number,
	y: number,
	z: number,
	c: { number },
	joint: string?, -- Motor6D name for body parts
	parent: string, -- the part this one hangs from
	jx: number,
	jy: number,
	jz: number,
}
export type Colors = { skin: { number }, top: { number }, bottom: { number }, tint: { number } }
export type Layout = { root: Piece, body: { Piece }, extras: { Piece }, height: number }

local rigdef = {}

-- Width and height scales for the creation build presets.
rigdef.BUILDS = {
	average = { 1, 1 },
	slight = { 0.86, 0.92 },
	tall = { 1, 1.12 },
	broad = { 1.25, 1 },
} :: { [string]: { number } }

rigdef.MAX_EXTRAS = 4
local EYES = { 30, 30, 30 }
local BOOTS = { 62, 48, 40 }

function rigdef.layout(build: string, hair: string, col: Colors): Layout
	local s = rigdef.BUILDS[build] or rigdef.BUILDS.average
	local kw, kh = s[1], s[2]
	local kd = 1 + (kw - 1) * 0.6
	local foot, shin, thigh = 0.3 * kh, 0.95 * kh, 0.95 * kh
	local hip = foot + shin + thigh
	local pelvis, chest = 0.55 * kh, 1.35 * kh
	local waist = hip + pelvis
	local neck = waist + chest
	local head = 1.3
	local tw, td = 1.7 * kw, 0.95 * kd
	local lw = 0.72 * kw
	local aw = 0.55 * kw
	local body: { Piece } = {}
	local function add(
		name: string,
		joint: string,
		parent: string,
		w: number,
		h: number,
		d: number,
		x: number,
		y: number,
		z: number,
		jx: number,
		jy: number,
		c: { number }
	)
		table.insert(body, {
			name = name,
			joint = joint,
			parent = parent,
			w = w,
			h = h,
			d = d,
			x = x,
			y = y,
			z = z,
			jx = jx,
			jy = jy,
			jz = 0,
			c = c,
		})
	end
	local rootY = hip + 0.3
	local root: Piece = {
		name = "HumanoidRootPart",
		parent = "",
		w = 2,
		h = 2,
		d = 1,
		x = 0,
		y = rootY,
		z = 0,
		jx = 0,
		jy = rootY,
		jz = 0,
		c = EYES,
	}
	add(
		"LowerTorso",
		"Root",
		"HumanoidRootPart",
		tw * 0.92,
		pelvis,
		td * 0.95,
		0,
		hip + pelvis / 2,
		0,
		0,
		rootY,
		col.bottom
	)
	add("UpperTorso", "Waist", "LowerTorso", tw, chest, td, 0, waist + chest / 2, 0, 0, waist, col.top)
	add("Head", "Neck", "UpperTorso", head, head, head * 0.95, 0, neck + head / 2, 0, 0, neck, col.skin)
	local upper, lower, hand = 0.85 * kh, 0.8 * kh, 0.4
	for _, side in { "Left", "Right" } do
		local k = if side == "Left" then -1 else 1
		local ax = k * (tw / 2 + aw / 2)
		local shoulder = neck - 0.15
		local elbow = neck - upper
		local wrist = elbow - lower
		add(
			side .. "UpperArm",
			side .. "Shoulder",
			"UpperTorso",
			aw,
			upper,
			aw * 1.1,
			ax,
			neck - upper / 2,
			0,
			ax,
			shoulder,
			col.top
		)
		add(
			side .. "LowerArm",
			side .. "Elbow",
			side .. "UpperArm",
			aw * 0.9,
			lower,
			aw,
			ax,
			elbow - lower / 2,
			0,
			ax,
			elbow,
			col.skin
		)
		add(
			side .. "Hand",
			side .. "Wrist",
			side .. "LowerArm",
			aw * 0.95,
			hand,
			aw * 1.05,
			ax,
			wrist - hand / 2,
			0,
			ax,
			wrist,
			col.skin
		)
		local lx = k * tw * 0.25
		local knee = foot + shin
		add(
			side .. "UpperLeg",
			side .. "Hip",
			"LowerTorso",
			lw,
			thigh,
			lw * 1.1,
			lx,
			knee + thigh / 2,
			0,
			lx,
			hip,
			col.bottom
		)
		add(
			side .. "LowerLeg",
			side .. "Knee",
			side .. "UpperLeg",
			lw * 0.88,
			shin,
			lw,
			lx,
			foot + shin / 2,
			0,
			lx,
			knee,
			col.bottom
		)
		add(
			side .. "Foot",
			side .. "Ankle",
			side .. "LowerLeg",
			lw * 0.95,
			foot,
			lw * 1.45,
			lx,
			foot / 2,
			-0.12,
			lx,
			foot,
			BOOTS
		)
	end

	local extras: { Piece } = {}
	local function extra(name: string, w: number, h: number, d: number, y: number, z: number, c: { number })
		table.insert(extras, {
			name = name,
			parent = "Head",
			w = w,
			h = h,
			d = d,
			x = 0,
			y = y,
			z = z,
			jx = 0,
			jy = y,
			jz = z,
			c = c,
		})
	end
	local top = neck + head
	local tint = col.tint
	extra("Face", 0.85, 0.24, 0.1, neck + 0.75, -head * 0.475 - 0.03, EYES)
	if hair ~= "none" then
		extra("Hair", 1.44, 0.36, 1.4, top + 0.05, 0, tint)
		if hair == "long" then
			extra("HairBack", 1.5, 1.9, 0.36, top - 0.95, 0.7, tint)
		elseif hair == "hood" then
			extra("HairBack", 1.62, 1.6, 1.3, neck + 0.7, 0.22, tint)
		elseif hair == "cap" then
			extra("HairMore", 1.3, 0.14, 0.6, top - 0.1, -0.95, tint)
		else
			extra("HairBack", 1.44, 0.85, 0.24, top - 0.4, 0.62, tint)
		end
		if hair == "bun" then
			extra("HairMore", 0.65, 0.5, 0.65, top + 0.48, 0.2, tint)
		end
	end
	local height = top
	for _, e in extras do
		height = math.max(height, e.y + e.h / 2)
	end
	return { root = root, body = body, extras = extras, height = height }
end

-- Joint offsets for a piece: C0 from its parent's centre and C1 from its own.
function rigdef.offsets(parent: Piece, p: Piece): ({ number }, { number })
	return { p.jx - parent.x, p.jy - parent.y, p.jz - parent.z }, { p.jx - p.x, p.jy - p.y, p.jz - p.z }
end

local SKINS = { { 245, 215, 190 }, { 225, 190, 150 }, { 195, 150, 110 }, { 145, 100, 70 }, { 95, 65, 48 } }
local HAIRS = { "short", "long", "bun", "short" }
local TINTS = { { 35, 30, 30 }, { 95, 62, 40 }, { 150, 70, 35 }, { 215, 180, 105 }, { 170, 170, 170 } }

-- A stable look for people without saved choices. Foes wear a hood so they read apart from villagers.
function rigdef.forPerson(id: string, top: { number }, hostile: boolean?): Layout
	local n = 7
	for i = 1, #id do
		n = (n * 31 + string.byte(id, i)) % 100003
	end
	return rigdef.layout("average", if hostile then "hood" else HAIRS[n % #HAIRS + 1], {
		skin = SKINS[(n // 7) % #SKINS + 1],
		top = top,
		bottom = if hostile then { 50, 52, 60 } else { 110, 90, 70 },
		tint = if hostile then { 70, 40, 40 } else TINTS[(n // 41) % #TINTS + 1],
	})
end

return rigdef
