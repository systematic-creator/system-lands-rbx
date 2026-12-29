--!strict
-- Vision cones cut from the server's grid, investigation marks and nearby people (B119).

local stealth = require(script.Parent.Parent.ui.stealth)
local theme = require(script.Parent.Parent.ui.theme)

local cones = {}
local S = 4
local HALF = math.rad(60)

local function rgb(c: { number }): Color3
	return Color3.fromRGB(c[1], c[2], c[3])
end

local function part(parent: Instance, color: Color3): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Material = Enum.Material.Neon
	p.Color = color
	p.Size = Vector3.one
	p.Transparency = 1
	p.Parent = parent
	return p
end

local function tag(parent: BasePart, text: string, y: number): TextLabel
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(180, 24)
	bb.StudsOffsetWorldSpace = Vector3.new(0, y, 0)
	bb.AlwaysOnTop = true
	bb.MaxDistance = 160
	bb.Adornee = parent
	bb.Parent = parent
	local l = Instance.new("TextLabel")
	l.Size = UDim2.fromScale(1, 1)
	l.BackgroundTransparency = 1
	l.TextColor3 = Color3.new(1, 1, 1)
	l.TextStrokeTransparency = 0.1
	l.Font = Enum.Font.GothamBold
	l.TextSize = 16
	l.Text = text
	l.Parent = bb
	return l
end

local function strip(p: BasePart, x: number, z: number, a: number, len: number, width: number)
	local dx, dz = math.cos(a), math.sin(a)
	local mid = Vector3.new((x + dx * len / 2) * S, 0.12, (z + dz * len / 2) * S)
	p.Size = Vector3.new(width, 0.08, math.max(0.1, len * S))
	p.CFrame = CFrame.lookAt(mid, mid + Vector3.new(dx, 0, dz))
end

function cones.new(console: boolean): any
	local folder = Instance.new("Folder")
	folder.Name = "StealthView"
	folder.Parent = workspace
	return {
		folder = folder,
		pool = {},
		people = {},
		signs = {},
		console = console,
		mode = "Automatic",
		selected = nil,
		next = 1,
	}
end

local function slot(v: any, i: number): any
	local c = v.pool[i]
	if not c then
		c = { rays = {}, mark = part(v.folder, rgb(theme.colors.warn)) }
		for k = 1, 12 do
			c.rays[k] = part(v.folder, Color3.new(1, 1, 1))
		end
		c.mark.Size = Vector3.new(3, 0.2, 3)
		c.label = tag(c.mark, "Checking here", 3)
		v.pool[i] = c
	end
	return c
end

local function hide(c: any)
	for _, r in c.rays do
		r.Transparency = 1
	end
	c.mark.Transparency = 1
	c.label.Visible = false
	c.id = nil
end

local function draw(c: any, cone: any, f: any)
	local color = rgb(theme.notice[f.notice] or theme.notice.Unaware)
	local base = math.atan2(cone.fz, cone.fx)
	local n = #cone.rays
	for k, r in c.rays do
		local len = cone.rays[k] or 0
		local edge = k == 1 or k == n
		strip(
			r,
			f.x,
			f.z,
			base - HALF + 2 * HALF * (k - 1) / math.max(n - 1, 1),
			len,
			if edge then 0.4 else 1.6
		)
		r.Color = color
		r.Transparency = if edge then 0.35 else 0.8
	end
	local check = cone.cx ~= nil
	c.label.Visible = check
	c.mark.Transparency = if check then 0.3 else 1
	if check then
		c.mark.Position = Vector3.new(cone.cx * S, 0.2, cone.cz * S)
	end
	c.id = cone.id
end

function cones.apply(v: any, snap: any, view: string, who: string)
	local sv = snap.stealth
	local seen = {}
	for _, p in if sv then sv.people else {} do
		seen[p.id] = true
		local r = v.people[p.id]
		if not r then
			local body = part(v.folder, Color3.fromRGB(70, 140, 110))
			body.Material = Enum.Material.SmoothPlastic
			body.Size = Vector3.new(2, 3.4, 1.2)
			body.Transparency = 0
			body.Position = Vector3.new(p.x * S, 1.7, p.z * S)
			local head = part(body, Color3.fromRGB(225, 190, 150))
			head.Material = Enum.Material.SmoothPlastic
			head.Size = Vector3.new(1.4, 1.4, 1.4)
			head.Transparency = 0
			head.Position = Vector3.new(p.x * S, 4.1, p.z * S)
			r = { body = body, head = head, label = tag(body, p.name, 4.6), x = p.x, z = p.z }
			v.people[p.id] = r
		elseif r.x ~= p.x or r.z ~= p.z then
			r.x, r.z = p.x, p.z
			r.body.Position = Vector3.new(p.x * S, 1.7, p.z * S)
			r.head.Position = Vector3.new(p.x * S, 4.1, p.z * S)
		end
		r.label.Text = p.name
	end
	for id, r in v.people do
		if not seen[id] then
			r.body:Destroy()
			v.people[id] = nil
		end
	end
	local shown = {}
	for _, g in if sv and sv.signs then sv.signs else {} do
		shown[g.id] = true
		if not v.signs[g.id] then
			local pile = part(v.folder, Color3.fromRGB(150, 105, 60))
			pile.Material = Enum.Material.SmoothPlastic
			pile.Size = Vector3.new(2.4, 0.8, 1.8)
			pile.Transparency = 0
			pile.Position = Vector3.new(g.x * S, 0.4, g.z * S)
			tag(pile, g.name, 3)
			v.signs[g.id] = pile
		end
	end
	for id, pile in v.signs do
		if not shown[id] then
			pile:Destroy()
			v.signs[id] = nil
		end
	end
	local list = {}
	local foes = {}
	if sv and snap.combat then
		for _, f in snap.combat.foes do
			foes[f.id] = f
		end
		local limit = stealth.limit(view, v.console, sv.sneaking[who] == true, v.mode)
		for _, c in stealth.pick(sv.cones, limit, v.selected, v.mode) do
			if foes[c.id] then
				table.insert(list, c)
			end
		end
	end
	-- Rebuild at most two cones per update, taking turns.
	local rebuilt = 0
	for k = 0, #list - 1 do
		local i = (v.next + k - 1) % #list + 1
		local c = slot(v, i)
		if rebuilt < 2 or c.id ~= list[i].id then
			draw(c, list[i], foes[list[i].id])
			rebuilt += 1
			if rebuilt == 2 then
				v.next = i + 1
			end
		end
	end
	for i = #list + 1, #v.pool do
		if v.pool[i].id then
			hide(v.pool[i])
		end
	end
	-- Ambush lines and the noise ring.
	v.lines = v.lines or {}
	local used = 0
	if sv and sv.plan then
		for _, l in sv.plan.lines do
			local t = foes[l.target]
			for _, m in snap.members do
				if t and m.id == l.id then
					used += 1
					local line = v.lines[used] or part(v.folder, Color3.fromRGB(255, 120, 220))
					v.lines[used] = line
					local dx, dz = t.x - m.x, t.z - m.z
					strip(line, m.x, m.z, math.atan2(dz, dx), math.sqrt(dx * dx + dz * dz), 0.6)
					line.Transparency = 0.2
				end
			end
		end
	end
	for i = used + 1, #v.lines do
		v.lines[i].Transparency = 1
	end
	if sv and sv.ring then
		if not v.ring then
			v.ring = part(v.folder, Color3.fromRGB(200, 220, 255))
			v.ring.Shape = Enum.PartType.Cylinder
		end
		local d = sv.ring.r * 2 * S
		v.ring.Size = Vector3.new(0.1, d, d)
		v.ring.CFrame = CFrame.new(sv.ring.x * S, 0.1, sv.ring.z * S) * CFrame.Angles(0, 0, math.pi / 2)
		v.ring.Transparency = 0.8
	elseif v.ring then
		v.ring.Transparency = 1
	end
end

return cones
