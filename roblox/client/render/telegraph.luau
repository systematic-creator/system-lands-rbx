--!strict
-- Draws foes, health bars, notice states, attack telegraphs and hit numbers (B034).
-- Heavy attacks are marked with a wider shape and the word HEAVY, so color is never the only cue.

local STUDS = 4
local stealth = require(script.Parent.Parent.ui.stealth)
local r15 = require(script.Parent.r15)
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local rigdef = require(Shared.core.rigdef)
local anim = require(Shared.core.anim)
local telegraph = {}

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

local function label(parent: Instance, y: number, h: number): TextLabel
	local l = Instance.new("TextLabel")
	l.Position = UDim2.fromOffset(0, y)
	l.Size = UDim2.new(1, 0, 0, h)
	l.BackgroundTransparency = 1
	l.TextColor3 = Color3.new(1, 1, 1)
	l.TextStrokeTransparency = 0.1
	l.Font = Enum.Font.GothamBold
	l.TextSize = 15
	l.Text = ""
	l.Parent = parent
	return l
end

local function bar(adornee: BasePart, height: number, withName: boolean): any
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(230, 48)
	bb.StudsOffsetWorldSpace = Vector3.new(0, height, 0)
	bb.AlwaysOnTop = true
	bb.MaxDistance = 160
	bb.Adornee = adornee
	bb.Parent = adornee
	local back = Instance.new("Frame")
	back.Position = UDim2.fromOffset(70, 38)
	back.Size = UDim2.fromOffset(90, 8)
	back.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
	back.BorderSizePixel = 0
	back.Parent = bb
	local fill = Instance.new("Frame")
	fill.BorderSizePixel = 0
	fill.Size = UDim2.fromScale(1, 1)
	fill.Parent = back
	return {
		gui = bb,
		back = back,
		fill = fill,
		top = label(bb, 0, 18),
		name = if withName then label(bb, 18, 18) else nil,
	}
end

local SHAPES: { [string]: { Vector3 } } = {
	beast = { Vector3.new(1.6, 1.6, 3.2), Vector3.new(1.3, 1.3, 1.3) },
	big = { Vector3.new(4, 3.4, 5.5), Vector3.new(2.4, 2.2, 2) },
}

function telegraph.new(): any
	local folder = Instance.new("Folder")
	folder.Name = "CombatView"
	folder.Parent = workspace
	return {
		folder = folder,
		foes = {},
		allies = {},
		packs = {},
		pops = {},
		frozen = false,
		speed = 1,
		bodies = r15.pool(24),
	}
end

local function makeFoe(v: any, f: any): any
	local shape = SHAPES[f.shape]
	local rig, model, body, y, barY
	if shape then
		model = Instance.new("Model")
		local color = if not f.hostile
			then Color3.fromRGB(225, 225, 215)
			elseif f.shape == "big" then Color3.fromRGB(90, 120, 60)
			else Color3.fromRGB(110, 105, 100)
		body = part(model, shape[1], color)
		local head = part(model, shape[2], color:Lerp(Color3.new(0, 0, 0), 0.3))
		head.CFrame = CFrame.new(0, shape[1].Y * 0.4, -shape[1].Z / 2 - 0.3)
		model.PrimaryPart = body
		y, barY = shape[1].Y / 2 + 0.6, shape[1].Y / 2 + 4
	else
		-- People and humanoid foes share the R15 rig (D69).
		rig = r15.take(
			v.bodies,
			rigdef.forPerson(f.id, if f.hostile then { 150, 50, 45 } else { 225, 225, 215 }, f.hostile)
		)
		model, body, y = rig.model, rig.root, rig.lift
		barY = 6.9 - y
	end
	model.Name = f.id
	local named = f.hostile == true or f.spared == true or f.ko ~= nil
	local b = bar(body, barY, named)
	b.fill.BackgroundColor3 = Color3.fromRGB(230, 80, 70)
	b.gui.Enabled = false -- drawn by render.plates, under the HUD
	b.named = named
	local warn = part(v.folder, Vector3.one, Color3.fromRGB(255, 170, 40))
	warn.Material = Enum.Material.Neon
	warn.Transparency = 1
	model.Parent = v.folder
	return {
		model = model,
		rig = rig,
		plateY = barY,
		bar = b,
		warn = warn,
		y = y,
		x = f.x,
		z = f.z,
		data = f,
	}
end

local function drop(v: any, r: any)
	if r.rig then
		r.bar.gui:Destroy()
		r15.give(v.bodies, r.rig)
	else
		r.model:Destroy()
	end
	r.warn:Destroy()
end

local function stateText(f: any): string
	local extra = stealth.state(f)
	if extra then
		return extra
	elseif f.state == "surrendered" then
		return "Surrendered"
	elseif f.state == "defeated" then
		return "Defeated"
	elseif f.state == "down" then
		return "DOWN"
	elseif f.act == "revive" then
		return string.format("Reviving %d%%", math.floor((f.prog or 0) * 100))
	elseif f.stun then
		return "Stunned"
	elseif f.hostile and f.act == "strike" then
		return if f.heavy then "!! HEAVY !!" else "! Attack"
	elseif f.block then
		return "Blocking"
	elseif f.notice then
		return stealth.meter(f.notice, f.meter or 0)
	end
	return ""
end

local function paint(b: any, f: any)
	b.top.Text = stateText(f)
	b.fill.Size = UDim2.fromScale(math.clamp(f.hp / math.max(f.max, 1), 0, 1), 1)
end

function telegraph.apply(v: any, snap: any, rigs: any)
	v.frozen = snap.speed == 0
	v.speed = snap.speed or 1
	local held = snap.stealth and snap.stealth.carry
	v.ax, v.az = nil, nil
	for id, rig in rigs.views do
		v.ax, v.az = rig.x, rig.z
		rig.row = nil
		rig.carrying = held ~= nil and held[id] ~= nil
	end
	local cb = snap.combat or { foes = {}, party = {}, packs = {} }
	local seen = {}
	for _, f in cb.foes do
		seen[f.id] = true
		local r = v.foes[f.id]
		if not r then
			r = makeFoe(v, f)
			v.foes[f.id] = r
		end
		r.data = f
		r.drawn = nil
		if v.frozen or (f.x - r.x) ^ 2 + (f.z - r.z) ^ 2 > 64 then
			r.x, r.z = f.x, f.z
		end
		if r.bar.name then
			r.bar.name.Text = string.format("%s %d/%d", f.name, f.hp, f.max)
			r.bar.back.Visible = f.state == "up"
			paint(r.bar, f)
		end
	end
	for id, r in v.foes do
		if not seen[id] then
			drop(v, r)
			v.foes[id] = nil
		end
	end
	local live = {}
	for _, m in cb.party do
		live[m.id] = true
		local rig = rigs.views[m.id]
		local b = v.allies[m.id]
		if rig and (not b or b.gui.Adornee ~= rig.model.PrimaryPart) then
			if b then
				b.gui:Destroy()
			end
			b = bar(rig.model.PrimaryPart, 6.4, false)
			b.fill.BackgroundColor3 = Color3.fromRGB(90, 210, 110)
			v.allies[m.id] = b
		end
		if b then
			paint(b, m)
			b.frac = math.clamp(m.hp / math.max(m.max, 1), 0, 1)
			b.want = cb.active or m.hp < m.max or m.act == "revive" or stealth.state(m) ~= nil
			b.gui.Enabled = false -- drawn by render.plates, under the HUD
			if rig then
				rig.down = m.state == "down"
				rig.row = m
				anim.observe(rig.rig.track, m)
			end
		end
	end
	for id, b in v.allies do
		if not live[id] then
			b.gui:Destroy()
			v.allies[id] = nil
		end
	end
	local packs = {}
	for _, p in cb.packs do
		packs[p.id] = true
		if not v.packs[p.id] then
			local box = part(v.folder, Vector3.new(2, 1.5, 1.5), Color3.fromRGB(140, 95, 50))
			box.CFrame = CFrame.new(p.x * STUDS, 0.75, p.z * STUDS)
			local b = bar(box, 3, false)
			b.back.Visible = false
			b.top.Text = "Your pack"
			v.packs[p.id] = box
		end
	end
	for id, box in v.packs do
		if not packs[id] then
			box:Destroy()
			v.packs[id] = nil
		end
	end
end

local function strip(
	p: BasePart,
	x: number,
	z: number,
	dx: number,
	dz: number,
	len: number,
	width: number,
	y: number
)
	local from = Vector3.new(x * STUDS, y, z * STUDS)
	local mid = from + Vector3.new(dx, 0, dz) * len * STUDS / 2
	p.Size = Vector3.new(width, 0.1, math.max(0.1, len * STUDS))
	p.CFrame = CFrame.lookAt(mid, mid + Vector3.new(dx, 0, dz))
end

local HEAVY, LIGHT = Color3.fromRGB(255, 50, 50), Color3.fromRGB(255, 180, 40)
local FALLEN = CFrame.Angles(0, 0, math.pi / 2)

function telegraph.step(v: any, dt: number)
	local k = math.min(1, dt * 12)
	for _, r in v.foes do
		local f = r.data
		if r.rig then
			local moving = math.abs(f.x - r.x) + math.abs(f.z - r.z) > 0.05
			local near = if v.ax then math.abs(r.x - v.ax) + math.abs(r.z - v.az) else 0
			r15.animate(r.rig, dt, moving, f, false, v.frozen, v.speed, near * STUDS)
		end
		if r.drawn == f then
			continue
		end
		if not v.frozen then
			r.x += (f.x - r.x) * k
			r.z += (f.z - r.z) * k
			if math.abs(f.x - r.x) + math.abs(f.z - r.z) < 0.005 then
				r.x, r.z = f.x, f.z
			end
		end
		if v.frozen or (r.x == f.x and r.z == f.z) then
			r.drawn = f
		end
		local fallen = f.state ~= "up"
		if r.rig then
			-- The clip lays the body down; the root stays upright.
			local at = Vector3.new(r.x * STUDS, if f.carried then 3.4 else r.y, r.z * STUDS)
			r.model:PivotTo(CFrame.lookAt(at, at + Vector3.new(f.fx, 0, f.fz)))
			r15.fade(r.rig, if fallen and not f.carried then 0.55 else 0)
		else
			local pos =
				Vector3.new(r.x * STUDS, if f.carried then 3.6 elseif fallen then 0.35 else r.y, r.z * STUDS)
			local cf = CFrame.lookAt(pos, pos + Vector3.new(f.fx, 0, f.fz))
			r.model:PivotTo(if fallen then cf * FALLEN else cf)
			local sink = if fallen and not f.carried then 0.55 else 0
			for _, q in r.model:GetChildren() do
				if q:IsA("BasePart") then
					q.LocalTransparencyModifier = sink
				end
			end
		end
		if f.act == "strike" and f.ax then
			local width = if f.ranged
				then 0.8
				elseif f.heavy then f.range * STUDS * 0.9
				else f.range * STUDS * 1.2
			if f.range > 3 and not f.ranged then
				width = 5
			end
			strip(r.warn, r.x, r.z, f.ax, f.az, f.range, width, 0.3)
			r.warn.Color = if f.heavy then HEAVY else LIGHT
			r.warn.Transparency = 0.75 - 0.5 * (f.prog or 0)
		else
			r.warn.Transparency = 1
		end
	end
	for i = #v.pops, 1, -1 do
		local p = v.pops[i]
		p.t += dt
		if p.t > 0.9 then
			p.part:Destroy()
			table.remove(v.pops, i)
		else
			p.part.Position += Vector3.new(0, dt * 3, 0)
		end
	end
end

function telegraph.event(v: any, e: any, rigs: any)
	if #v.pops > 12 then
		return
	end
	local r = v.foes[e.target] or rigs.views[e.target]
	if not r then
		return
	end
	local p = part(v.folder, Vector3.one * 0.2, Color3.new())
	p.Transparency = 1
	p.Position = Vector3.new(r.x * STUDS, 5, r.z * STUDS)
	local b = bar(p, 0, false)
	b.back.Visible = false
	b.top.TextSize = 20
	if e.type == "Miss" then
		b.top.Text = "Miss"
	else
		b.top.Text = tostring(e.amount) .. (if e.crit then " crit!" elseif e.blocked then " blocked" else "")
		b.top.TextColor3 = if rigs.views[e.target]
			then Color3.fromRGB(255, 120, 110)
			else Color3.fromRGB(255, 240, 150)
	end
	table.insert(v.pops, { part = p, t = 0 })
end

return telegraph
