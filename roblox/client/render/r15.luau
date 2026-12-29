--!strict
-- Pooled R15 rigs drawn on the client (B143, B144, D69).
-- Only the root is anchored. Motor6D joints hold the body, and clips drive their Transform.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local rigdef = require(Shared.core.rigdef)
local anim = require(Shared.core.anim)

local r15 = {}
local IDENTITY = CFrame.new()
local rad = math.rad

-- Hook for uploaded animations. When set, lookup(key) returns an asset ID and the rig
-- plays it through an Animator. With no lookup every clip is driven in code.
r15.lookup = nil :: ((string) -> string?)?

local function part(parent: Instance, name: string): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = false
	p.Massless = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Material = Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function v3(a: { number }): Vector3
	return Vector3.new(a[1], a[2], a[3])
end

local function build(layout: rigdef.Layout): any
	local model = Instance.new("Model")
	local root = part(model, layout.root.name)
	root.Anchored = true
	root.Massless = false
	root.Transparency = 1
	root.Size = Vector3.new(layout.root.w, layout.root.h, layout.root.d)
	model.PrimaryPart = root
	local byName: { [string]: BasePart } = { [root.Name] = root }
	local joints: { [string]: Motor6D } = {}
	local parts: { BasePart } = {}
	for _, b in layout.body do
		local p = part(model, b.name)
		byName[b.name] = p
		table.insert(parts, p)
		local m = Instance.new("Motor6D")
		m.Name = b.joint :: string
		m.Part0 = byName[b.parent]
		m.Part1 = p
		m.Parent = p
		joints[m.Name] = m
	end
	-- A fixed set of accessory slots, so any pooled rig can wear any look.
	local extras = {}
	for i = 1, rigdef.MAX_EXTRAS do
		local p = part(model, "Extra" .. i)
		local w = Instance.new("Weld")
		w.Part0 = byName.Head
		w.Part1 = p
		w.Parent = p
		extras[i] = { part = p, weld = w }
		table.insert(parts, p)
	end
	return {
		model = model,
		root = root,
		byName = byName,
		joints = joints,
		extras = extras,
		parts = parts,
		track = anim.new(),
		pose = {},
		from = {},
		live = {},
		now = {},
		blend = 1,
		wait = 0,
		shown = nil,
		lift = 0,
		height = 0,
	}
end

local function dress(rig: any, layout: rigdef.Layout)
	local defs: { [string]: rigdef.Piece } = {}
	defs[layout.root.name] = layout.root
	local function fit(p: BasePart, d: rigdef.Piece)
		p.Size = Vector3.new(d.w, d.h, d.d)
		p.Color = Color3.fromRGB(d.c[1], d.c[2], d.c[3])
		p.CFrame = rig.root.CFrame * CFrame.new(d.x - layout.root.x, d.y - layout.root.y, d.z - layout.root.z)
		p.Transparency = 0
		p.LocalTransparencyModifier = 0
	end
	for _, d in layout.body do
		defs[d.name] = d
		fit(rig.byName[d.name], d)
		local c0, c1 = rigdef.offsets(defs[d.parent], d)
		local m = rig.joints[d.joint :: string]
		m.C0, m.C1, m.Transform = CFrame.new(v3(c0)), CFrame.new(v3(c1)), IDENTITY
	end
	for i, e in rig.extras do
		local d = layout.extras[i]
		if d then
			fit(e.part, d)
			e.part.Name = d.name
			e.weld.C0 = CFrame.new(v3((rigdef.offsets(defs.Head, d))))
		else
			e.part.Name = "Extra" .. i
			e.part.Size = Vector3.new(0.1, 0.1, 0.1)
			e.part.Transparency = 1
			e.weld.C0 = IDENTITY
		end
	end
	rig.lift, rig.height = layout.root.y, layout.height
	table.clear(rig.live)
	table.clear(rig.pose)
	table.clear(rig.from)
	rig.shown, rig.blend, rig.wait, rig.fade, rig.settled = nil, 1, 0, 0, false
	anim.reset(rig.track)
end

function r15.pool(cap: number): any
	return { free = {}, cap = cap, made = 0 }
end

function r15.take(pool: any, layout: rigdef.Layout): any
	local rig = table.remove(pool.free)
	if not rig then
		rig = build(layout)
		pool.made += 1
	end
	dress(rig, layout)
	rig.track.t = (pool.made * 0.37) % 3
	return rig
end

local function stopAsset(rig: any)
	if rig.asset then
		rig.asset:Stop(anim.BLEND)
		rig.asset = nil
	end
end

function r15.give(pool: any, rig: any)
	stopAsset(rig)
	if #pool.free >= pool.cap then
		rig.model:Destroy()
		return
	end
	rig.model.Name = "Pooled"
	rig.model.Parent = nil
	table.insert(pool.free, rig)
end

function r15.fade(rig: any, amount: number)
	if rig.fade == amount then
		return
	end
	rig.fade = amount
	for _, p in rig.parts do
		p.LocalTransparencyModifier = amount
	end
end

local function playAsset(rig: any, name: string, id: string): boolean
	local ok = pcall(function()
		if not rig.animator then
			local ctl = Instance.new("AnimationController")
			ctl.Parent = rig.model
			local a = Instance.new("Animator")
			a.Parent = ctl
			rig.animator, rig.assets = a, {}
		end
		local track = rig.assets[name]
		if not track then
			local a = Instance.new("Animation")
			a.AnimationId = "rbxassetid://" .. id
			track = rig.animator:LoadAnimation(a)
			track.Looped = anim.clips[name].loop == true
			rig.assets[name] = track
		end
		track:Play(anim.BLEND)
		rig.asset = track
	end)
	return ok
end

local function write(m: Motor6D, p: { number })
	m.Transform = CFrame.new(p[4], p[5], p[6]) * CFrame.Angles(rad(p[1]), rad(p[2]), rad(p[3]))
end

-- Advances and shows the rig's clip. While frozen the pose holds, except that a rig
-- that has never been posed, or whose state changed, snaps to its clip.
function r15.animate(
	rig: any,
	dt: number,
	moved: boolean,
	row: any?,
	carrying: boolean?,
	frozen: boolean,
	speed: number?,
	dist: number?
)
	local name, t =
		anim.advance(rig.track, if frozen then 0 else dt, moved and not frozen, row, carrying, speed)
	local changed = name ~= rig.shown
	if frozen and not changed then
		if rig.asset then
			rig.asset:AdjustSpeed(0)
		end
		return
	end
	local every = anim.interval(dist or 0, row and row.far, name == "idle" or name == "carry_idle")
	rig.wait += dt
	if not changed and (rig.wait < every or rig.settled) then
		return
	end
	local step = rig.wait
	rig.wait = 0
	local clip = anim.clips[name]
	local snap = (frozen or every == math.huge) and changed
	if snap and clip.hold then
		rig.track.t, t = clip.len, clip.len
	end
	if changed then
		local first = rig.shown == nil
		rig.shown, rig.settled = name, false
		stopAsset(rig)
		local kind, id = anim.source(name, r15.lookup)
		if kind == "asset" and id and playAsset(rig, name, id) then
			return
		end
		for j, p in rig.live do
			local f = rig.from[j] or { 0, 0, 0, 0, 0, 0 }
			table.move(p, 1, 6, 1, f)
			rig.from[j] = f
		end
		rig.blend = if first or snap then 1 else 0
	elseif rig.asset then
		rig.asset:AdjustSpeed(1)
		return
	end
	anim.sample(name, t, rig.pose)
	rig.blend = math.min(1, rig.blend + step / anim.BLEND)
	local k = rig.blend
	local set = anim.sets[name]
	local now = rig.now
	table.clear(now)
	for j in set do
		now[j] = true
	end
	for j in rig.from do
		if not set[j] then
			local p = rig.pose[j]
			for n = 1, 6 do
				p[n] = 0
			end
			now[j] = true
		end
	end
	for j in now do
		local target = rig.pose[j]
		local cur = rig.live[j]
		if not cur then
			cur = { 0, 0, 0, 0, 0, 0 }
			rig.live[j] = cur
		end
		local f = rig.from[j]
		for n = 1, 6 do
			local a = if f then f[n] else 0
			cur[n] = a + (target[n] - a) * k
		end
		write(rig.joints[j], cur)
	end
	if k >= 1 then
		for j in rig.from do
			if not set[j] then
				rig.live[j] = nil
			end
		end
		table.clear(rig.from)
		rig.settled = clip.hold == true and t >= clip.len
	end
end

return r15
