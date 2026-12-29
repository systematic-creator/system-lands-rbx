--!strict
-- Scriptable camera for first person, third person and top-down (B010, spec 3.8).

local blend = require(script.Parent.blend)

local STUDS = 4
local FOV = 60
local TOP_PITCH = math.rad(-60)

export type Rig = {
	view: string, -- "first" | "third" | "top"
	lastDirect: string,
	yaw: number,
	pitch: number,
	tiles: number,
	panX: number,
	panZ: number,
	panned: boolean,
	from: CFrame,
	mix: blend.Blend,
	switches: number,
}

local rig = {}

function rig.new(): Rig
	return {
		view = "third",
		lastDirect = "third",
		yaw = 0,
		pitch = math.rad(-15),
		tiles = 16,
		panX = 0,
		panZ = 0,
		panned = false,
		from = CFrame.new(),
		mix = blend.new(0.35),
		switches = 0,
	}
end

function rig.setView(r: Rig, view: string)
	if view == r.view then
		return
	end
	r.from = workspace.CurrentCamera.CFrame
	blend.start(r.mix)
	if r.view ~= "top" then
		r.lastDirect = r.view
	end
	if view == "top" then
		r.yaw = blend.snapYaw(r.yaw)
		r.panned = false
	elseif view == "third" then
		r.pitch = math.clamp(r.pitch, math.rad(-60), math.rad(20))
	end
	r.view = view
	r.switches += 1
end

function rig.look(r: Rig, dYaw: number, dPitch: number)
	if r.view == "top" then
		return
	end
	r.yaw += dYaw
	local lo, hi = if r.view == "first" then -75 else -60, if r.view == "first" then 75 else 20
	r.pitch = math.clamp(r.pitch + dPitch, math.rad(lo), math.rad(hi))
end

function rig.rotate(r: Rig, dir: number)
	if r.view == "top" then
		r.from = workspace.CurrentCamera.CFrame
		blend.start(r.mix)
		r.yaw = blend.snapYaw(r.yaw) + dir * math.pi / 2
	end
end

function rig.reset(r: Rig)
	r.yaw = 0
	r.tiles = 16
	r.panned = false
	r.pitch = math.rad(-15)
end

function rig.zoom(r: Rig, deltaTiles: number)
	r.tiles = math.clamp(r.tiles + deltaTiles, 9, 26)
end

function rig.pan(r: Rig, right: number, forward: number, members: { blend.Point })
	if r.view ~= "top" or (right == 0 and forward == 0) then
		return
	end
	local dx, dz = blend.toWorld(r.yaw, right, forward)
	r.panX, r.panZ = blend.clampPan(r.panX + dx, r.panZ + dz, members, 24)
	r.panned = true
end

function rig.update(r: Rig, x: number, z: number, dt: number)
	local cam = workspace.CurrentCamera
	cam.CameraType = Enum.CameraType.Scriptable
	cam.FieldOfView = FOV
	if not r.panned then
		r.panX, r.panZ = x, z
	end
	local target: CFrame
	local focus: Vector3
	if r.view == "top" then
		local vp = cam.ViewportSize
		local dist = blend.distanceFor(r.tiles, STUDS, FOV, vp.X / math.max(vp.Y, 1))
		focus = Vector3.new(r.panX * STUDS, 0, r.panZ * STUDS)
		target = CFrame.new(focus) * CFrame.fromEulerAnglesYXZ(TOP_PITCH, r.yaw, 0) * CFrame.new(0, 0, dist)
	elseif r.view == "first" then
		focus = Vector3.new(x * STUDS, 4.6, z * STUDS)
		target = CFrame.new(focus) * CFrame.fromEulerAnglesYXZ(r.pitch, r.yaw, 0)
	else
		focus = Vector3.new(x * STUDS, 5, z * STUDS)
		target = CFrame.new(focus) * CFrame.fromEulerAnglesYXZ(r.pitch, r.yaw, 0) * CFrame.new(1.5, 0, 14)
	end
	local w = blend.step(r.mix, dt)
	cam.CFrame = if w >= 1 then target else r.from:Lerp(target, w)
	cam.Focus = CFrame.new(focus)
end

return rig
