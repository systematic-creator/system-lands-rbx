--!strict
-- Client rigs (B014): smooths between 10 Hz snapshots, freezes on pause, draws dashed order previews.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local creation = require(ReplicatedStorage:WaitForChild("Shared").system.creation)

local STUDS = 4
local COLORS = { Color3.fromRGB(60, 110, 200), Color3.fromRGB(220, 140, 50), Color3.fromRGB(150, 80, 170) }

type View = {
	model: Model,
	parts: { BasePart },
	label: TextLabel,
	bb: BillboardGui,
	ring: BasePart,
	x: number,
	z: number,
	fromX: number,
	fromZ: number,
	toX: number,
	toZ: number,
	fx: number,
	fz: number,
	t: number,
	color: Color3,
	index: number,
	down: boolean?,
	leadX: number?,
	leadZ: number?,
	dx: number?,
	dz: number?,
	dfx: number?,
	dfz: number?,
	flags: number?,
	lift: number,
	dressed: boolean,
}

export type Rigs = {
	folder: Folder,
	marks: Folder,
	views: { [string]: View },
	frozen: boolean,
	cursor: BasePart,
	markKey: string,
	pool: { BasePart },
	goals: { BasePart },
	nums: { TextLabel },
	goalBb: { BillboardGui },
	selected: string?,
}

local rigs = {}

local function part(parent: Instance, size: Vector3, color: Color3): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Material = Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Size = size
	p.Color = color
	p.Parent = parent
	return p
end

local function disc(parent: Instance, diameter: number, color: Color3): Part
	local p = part(parent, Vector3.new(0.1, diameter, diameter), color)
	p.Shape = Enum.PartType.Cylinder
	p.Material = Enum.Material.Neon
	return p
end

local FLAT = CFrame.Angles(0, 0, math.pi / 2)
local LYING = CFrame.Angles(math.pi / 2, 0, 0)

local function placeDisc(p: BasePart, x: number, z: number, y: number)
	p.CFrame = CFrame.new(x * STUDS, y, z * STUDS) * FLAT
end

function rigs.new(): Rigs
	local folder = Instance.new("Folder")
	folder.Name = "ClientRigs"
	folder.Parent = workspace
	local marks = Instance.new("Folder")
	marks.Name = "OrderMarks"
	marks.Parent = folder
	local cursor = part(folder, Vector3.new(STUDS, 0.1, STUDS), Color3.new(1, 1, 1))
	cursor.Material = Enum.Material.Neon
	cursor.Transparency = 1
	return {
		folder = folder,
		marks = marks,
		views = {},
		frozen = false,
		cursor = cursor,
		markKey = "",
		pool = {},
		goals = {},
		nums = {},
		goalBb = {},
	}
end

local function make(r: Rigs, m: any, index: number, look: any?): View
	local model = Instance.new("Model")
	model.Name = m.id
	local color = COLORS[(index - 1) % #COLORS + 1]
	local parts: { BasePart } = {}
	local lift, labelY = 1.7, 4.6
	if look then
		-- The chosen appearance (B077). The torso is the pivot.
		local blocks = creation.figure(look)
		lift = blocks[1].y
		local top = 0
		for _, b in blocks do
			local p = part(model, Vector3.new(b.w, b.h, b.d), Color3.fromRGB(b.c[1], b.c[2], b.c[3]))
			p.CFrame = CFrame.new(b.x, b.y - lift, b.z)
			table.insert(parts, p)
			top = math.max(top, b.y + b.h / 2)
		end
		labelY = math.max(6.3, top + 1.2) - lift
	else
		local torso = part(model, Vector3.new(2, 3.4, 1.2), color)
		local head = part(model, Vector3.new(1.4, 1.4, 1.4), Color3.fromRGB(225, 190, 150))
		head.CFrame = CFrame.new(0, 2.4, 0)
		local face = part(model, Vector3.new(0.9, 0.3, 0.2), Color3.fromRGB(30, 30, 30))
		face.CFrame = CFrame.new(0, 2.5, -0.75)
		parts = { torso, head, face }
	end
	local body = parts[1]
	model.PrimaryPart = body
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(160, 26)
	bb.StudsOffsetWorldSpace = Vector3.new(0, labelY, 0)
	bb.AlwaysOnTop = true
	bb.Adornee = body
	bb.Parent = body
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0.2
	label.Font = Enum.Font.GothamBold
	label.TextSize = 18
	label.Text = m.name
	label.Parent = bb
	model.Parent = r.folder
	return {
		model = model,
		parts = parts,
		lift = lift,
		dressed = look ~= nil,
		label = label,
		bb = bb,
		ring = disc(r.folder, 4.5, Color3.fromRGB(255, 240, 120)),
		x = m.x,
		z = m.z,
		fromX = m.x,
		fromZ = m.z,
		toX = m.x,
		toZ = m.z,
		fx = m.fx,
		fz = m.fz,
		t = 1,
		color = color,
		index = index,
	}
end

-- Pooled order marks: parts are reused instead of destroyed and recreated on every change.
local function takePart(r: Rigs, i: number): BasePart
	local pool = r.pool
	local p = pool[i]
	if not p then
		p = part(r.marks, Vector3.one, Color3.new(1, 1, 1))
		p.Material = Enum.Material.Neon
		pool[i] = p
	end
	p.Transparency = 0
	return p
end

local function takeGoal(r: Rigs, i: number): BasePart
	local pool = r.goals
	local g = pool[i]
	if not g then
		g = disc(r.marks, 2.5, Color3.new(1, 1, 1))
		local bb = Instance.new("BillboardGui")
		bb.Size = UDim2.fromOffset(30, 30)
		bb.StudsOffsetWorldSpace = Vector3.new(0, 2, 0)
		bb.AlwaysOnTop = true
		bb.Parent = g
		local num = Instance.new("TextLabel")
		num.Name = "Num"
		num.Size = UDim2.fromScale(1, 1)
		num.BackgroundColor3 = Color3.new(0, 0, 0)
		num.BackgroundTransparency = 0.3
		num.TextColor3 = Color3.new(1, 1, 1)
		num.Font = Enum.Font.GothamBold
		num.TextSize = 18
		num.Parent = bb
		pool[i] = g
		r.nums[i] = num
		r.goalBb[i] = bb
	end
	g.Transparency = 0
	r.goalBb[i].Enabled = true
	return g
end

local function drawMarks(r: Rigs, snap: any, selected: string?)
	local key = { tostring(snap.speed == 0), tostring(selected) }
	for _, m in snap.members do
		for _, o in m.orders do
			table.insert(
				key,
				string.format("%s%s%.1f%.1f%s", m.id, o.kind, o.x or 0, o.z or 0, tostring(o.started))
			)
		end
		if #m.orders > 0 then
			table.insert(key, string.format("%d,%d", math.floor(m.x * 2), math.floor(m.z * 2)))
		end
	end
	local joined = table.concat(key, ";")
	if joined == r.markKey then
		return
	end
	r.markKey = joined
	local usedParts, usedGoals = 0, 0
	for index, m in snap.members do
		local v = r.views[m.id]
		if not v then
			continue
		end
		-- Each member's path is shifted sideways a little so parallel paths stay apart,
		-- and paths of members that are not selected are dimmed.
		local dim = selected ~= nil and selected ~= "all" and m.id ~= selected
		local lane = (index - (#snap.members + 1) / 2) * 0.35
		local px, pz = m.x, m.z
		for i, o in m.orders do
			if o.x and o.z then
				local a = Vector3.new(px * STUDS, 0.3, pz * STUDS)
				local b = Vector3.new(o.x * STUDS, 0.3, o.z * STUDS)
				local len = (b - a).Magnitude
				local dir = if len > 0.01 then (b - a) / len else Vector3.new(0, 0, 1)
				local side = Vector3.new(-dir.Z, 0, dir.X) * lane
				if len > 0.5 then
					local n = math.min(40, math.floor(len / 3))
					for k = 1, n do
						local pos = a:Lerp(b, (k - 0.5) / n) + side
						usedParts += 1
						local dash = takePart(r, usedParts)
						dash.Size = Vector3.new(0.5, 0.1, math.min(1.6, len / n * 0.6))
						dash.Color = v.color
						dash.Transparency = if dim then 0.65 else 0
						dash.CFrame = CFrame.lookAt(pos, pos + (b - a))
					end
				end
				usedGoals += 1
				local goal = takeGoal(r, usedGoals)
				goal.Color = v.color
				goal.Transparency = if dim then 0.65 else 0
				placeDisc(goal, o.x + side.X / STUDS, o.z + side.Z / STUDS, 0.35)
				local bb = r.goalBb[usedGoals]
				local num = r.nums[usedGoals]
				if num then
					num.Text = tostring(i)
					num.TextTransparency = if dim then 0.6 else 0
				end
				if bb then
					bb.StudsOffsetWorldSpace = Vector3.new(side.X, 2, side.Z)
				end
				px, pz = o.x, o.z
			end
		end
	end
	for i = usedParts + 1, #r.pool do
		r.pool[i].Transparency = 1
	end
	for i = usedGoals + 1, #r.goals do
		r.goals[i].Transparency = 1
		r.goalBb[i].Enabled = false
	end
end

function rigs.apply(r: Rigs, snap: any, selected: string?)
	r.selected = selected or r.selected
	r.frozen = snap.speed == 0
	local seen: { [string]: boolean } = {}
	for i, m in snap.members do
		seen[m.id] = true
		local v = r.views[m.id]
		local look = snap.looks and snap.looks[m.id]
		if v and look and not v.dressed then
			v.model:Destroy()
			v.ring:Destroy()
			v = nil :: any
		end
		if not v then
			v = make(r, m, i, look)
			r.views[m.id] = v
		end
		local jump = (m.x - v.x) ^ 2 + (m.z - v.z) ^ 2 > 64
		if r.frozen or jump then
			v.x, v.z, v.toX, v.toZ, v.t = m.x, m.z, m.x, m.z, 1
		elseif m.x ~= v.toX or m.z ~= v.toZ then
			v.fromX, v.fromZ, v.toX, v.toZ, v.t = v.x, v.z, m.x, m.z, 0
		end
		v.fx, v.fz = m.fx, m.fz
	end
	for id, v in r.views do
		if not seen[id] then
			v.model:Destroy()
			v.ring:Destroy()
			r.views[id] = nil
		end
	end
	drawMarks(r, snap, r.selected)
end

function rigs.step(r: Rigs, dt: number, selected: string, hidden: string?)
	for id, v in r.views do
		if not r.frozen and v.t < 1 then
			v.t = math.min(1, v.t + dt / 0.1)
			v.x = v.fromX + (v.toX - v.fromX) * v.t
			v.z = v.fromZ + (v.toZ - v.fromZ) * v.t
		end
		local x, z = v.x + (v.leadX or 0), v.z + (v.leadZ or 0)
		local flags = (if v.down then 1 else 0)
			+ (if id == hidden then 2 else 0)
			+ (if id == selected or selected == "all" then 4 else 0)
		if v.dx == x and v.dz == z and v.dfx == v.fx and v.dfz == v.fz and v.flags == flags then
			continue -- nothing changed since the last frame
		end
		v.dx, v.dz, v.dfx, v.dfz, v.flags = x, z, v.fx, v.fz, flags
		local pos = Vector3.new(x * STUDS, if v.down then 0.7 else v.lift, z * STUDS)
		local cf = CFrame.lookAt(pos, pos + Vector3.new(v.fx, 0, v.fz))
		v.model:PivotTo(if v.down then cf * LYING else cf)
		local hide = if id == hidden then 1 else 0
		for _, p in v.parts do
			p.LocalTransparencyModifier = hide
		end
		v.label.Visible = hide == 0
		placeDisc(v.ring, x, z, 0.2)
		v.ring.Transparency = if (id == selected or selected == "all") and hide == 0 then 0.3 else 1
	end
end

function rigs.lead(r: Rigs, id: string?, ox: number, oz: number)
	for key, v in r.views do
		v.leadX = if key == id then ox else 0
		v.leadZ = if key == id then oz else 0
	end
end

function rigs.position(r: Rigs, id: string): (number?, number?)
	local v = r.views[id]
	if v then
		return v.x + (v.leadX or 0), v.z + (v.leadZ or 0)
	end
	return nil, nil
end

function rigs.setCursor(r: Rigs, x: number?, z: number?)
	if x and z then
		r.cursor.CFrame = CFrame.new(x * STUDS, 0.25, z * STUDS)
		r.cursor.Transparency = 0.4
	else
		r.cursor.Transparency = 1
	end
end

function rigs.onScreen(r: Rigs, id: string): boolean
	local v = r.views[id]
	if not v then
		return false
	end
	local _, visible = workspace.CurrentCamera:WorldToViewportPoint(Vector3.new(v.x * STUDS, 2, v.z * STUDS))
	return visible
end

return rigs
