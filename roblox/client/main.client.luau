--!strict
-- Client entry (B015): connects input, camera, rigs and HUD to the session host.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")

local RobloxShared = ReplicatedStorage:WaitForChild("RobloxShared")
local remotes = require(RobloxShared.remotes)
local here = script.Parent
local perfOverlay = require(here.perf_overlay)
local rig = require(here.camera.rig)
local blend = require(here.camera.blend)
local router = require(here.input.router)
local gamepad = require(here.input.gamepad)
local touch = require(here.input.touch)
local reticle = require(here.input.reticle)
local rigs = require(here.render.rigs)
local hudProto = require(here.ui.hud_proto)
local timeBanner = require(here.ui.time_banner)
local slotsUi = require(here.ui.slots)
local fadeOccluders = require(here.render.occlusion).new()
local saveIndicator = require(here.ui.save_indicator)

local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local gui = Instance.new("ScreenGui")
gui.Name = "SystemLands"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
gui.Parent = playerGui

local buildLabel = Instance.new("TextLabel")
buildLabel.Name = "BuildLabel"
buildLabel.Position = UDim2.fromOffset(8, 4)
buildLabel.Size = UDim2.new(0.3, -8, 0, 44)
buildLabel.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
buildLabel.BackgroundTransparency = 0.25
buildLabel.TextColor3 = Color3.new(1, 1, 1)
buildLabel.Font = Enum.Font.GothamMedium
buildLabel.TextScaled = true
buildLabel.Text = "System Lands: waiting for server..."
buildLabel.Parent = gui
local limit = Instance.new("UITextSizeConstraint")
limit.MaxTextSize = 20
limit.Parent = buildLabel

perfOverlay.start(gui)
local perf = gui:FindFirstChild("PerfReadout") :: TextLabel
perf.Position = UDim2.new(1, -8, 0, 4)
local perfScale = Instance.new("UIScale")
perfScale.Scale = if GuiService:IsTenFootInterface() then 1.3 else 0.75
perfScale.Parent = perf

local commandRemote, eventRemote = remotes.waitFor()
local function send(cmd: { [string]: any })
	commandRemote:FireServer(cmd)
end

local cam = rig.new()
local views = rigs.new()
local cursor = reticle.new()
local setBanner = timeBanner.new(gui)
local snap: any = nil
local selected = "m1"
local focusId = "m1"
local sprint = false
local hud: any = nil
local panel: any = slotsUi.new(gui, send, GuiService:IsTenFootInterface())
local showSave = saveIndicator.new(gui)

local r = router.new(function(): string
	if panel.isOpen() or (hud and hud.menuOpen()) then
		return "menu"
	end
	return if cam.view == "top" then "top" else "direct"
end)
hud = hudProto.new(gui, r, GuiService:IsTenFootInterface())
local pad = gamepad.start(r)
hud.root.Visible = false

local function refresh()
	if snap then
		setBanner(snap.elapsed, snap.speed)
		hud.update(snap, selected, cam.view, cam.switches, pad.using, sprint)
	end
end

local function ids(): { string }
	local list = {}
	for _, m in snap.members do
		table.insert(list, m.id)
	end
	return list
end

local function member(id: string): any
	for _, m in snap.members do
		if m.id == id then
			return m
		end
	end
	return nil
end

local function selectMember(id: string)
	selected = id
	if id ~= "all" then
		focusId = id
		cam.panned = false
		local m = member(id)
		if m then
			reticle.place(cursor, m.x, m.z)
		end
		if cam.view ~= "top" then
			send({ type = "SetControl", member = id })
		end
	end
	refresh()
end

local function order(kind: string, x: number?, z: number?)
	-- While paused, orders queue up as a plan. Otherwise a new order replaces the current one.
	send({ type = "IssueOrder", member = selected, kind = kind, x = x, z = z, append = snap.speed == 0 })
end

local function actAt(x: number, z: number, allowPick: boolean)
	local picked = if allowPick then reticle.pick(snap.members, x, z, 0.8) else nil
	if picked then
		selectMember(picked)
		return
	end
	local sx, sz = reticle.snapped(x, z)
	order("Move", sx, sz)
end

local function on(action: string, fn: (any?) -> ())
	router.on(r, action, function(arg)
		if snap then
			fn(arg)
		end
	end)
end

local input: any
on("view", function()
	if cam.view == "top" then
		rig.setView(cam, cam.lastDirect)
		selectMember(focusId)
	else
		rig.setView(cam, "top")
		sprint = false
		send({ type = "SetControl" })
		local m = member(focusId)
		reticle.place(cursor, m.x, m.z)
	end
	input.setStickVisible(cam.view ~= "top")
	refresh()
end)
on("toggleFirst", function()
	if cam.view ~= "top" then
		rig.setView(cam, if cam.view == "first" then "third" else "first")
		refresh()
	end
end)
on("pause", function()
	send({ type = "TogglePause" })
end)
on("speed", function()
	send({ type = "SetSpeed", speed = router.nextSpeed(snap.speed) })
end)
on("sprint", function()
	sprint = not sprint
	refresh()
end)
on("select", function(id)
	selectMember(id :: string)
end)
on("next", function()
	selectMember(router.cycle(ids(), focusId, 1))
end)
on("prev", function()
	selectMember(router.cycle(ids(), focusId, -1))
end)
on("all", function()
	if cam.view == "top" then
		selectMember("all")
	end
end)
on("rotateLeft", function()
	rig.rotate(cam, 1)
end)
on("rotateRight", function()
	rig.rotate(cam, -1)
end)
on("zoomIn", function()
	rig.zoom(cam, -3)
end)
on("zoomOut", function()
	rig.zoom(cam, 3)
end)
on("confirm", function()
	if cam.view == "top" then
		actAt(cursor.x, cursor.z, false)
	end
end)
router.on(r, "cancel", function()
	if panel.isOpen() then
		panel.back()
	elseif not snap then
		return
	elseif hud.menuOpen() then
		hud.closeMenu()
	elseif cam.view == "top" then
		send({ type = if snap.speed == 0 then "UndoOrder" else "ClearOrders", member = selected })
	end
end)
on("orders", function()
	local list: { any } = {
		{ label = "Follow", action = "order", arg = "Follow" },
		{ label = "Hold", action = "order", arg = "Hold" },
		{ label = "Clear orders", action = "clear" },
		{ label = "Change speed", action = "speed" },
		{ label = "Reset camera", action = "resetCam" },
	}
	if cam.view == "top" and snap.world and snap.world.prompt then
		table.insert(list, 1, { label = "Leader: interact", action = "interact" })
	end
	if cam.view ~= "top" then
		table.insert(list, 1, { label = "All follow", action = "allFollow" })
		table.insert(list, 2, { label = "All hold", action = "allHold" })
	end
	table.insert(list, { label = "Close", action = "noop" })
	hud.openMenu(list)
end)
on("order", function(kind)
	order(kind :: string)
end)
on("allFollow", function()
	send({ type = "IssueOrder", member = "all", kind = "Follow" })
end)
on("allHold", function()
	send({ type = "IssueOrder", member = "all", kind = "Hold" })
end)
on("clear", function()
	send({ type = "ClearOrders", member = selected })
end)
on("resetCam", function()
	rig.reset(cam)
end)
on("interact", function()
	send({ type = "Interact" })
end)
on("pack", function()
	panel.openGoods()
end)
router.on(r, "menuUp", function()
	if panel.isOpen() then
		panel.move(-1)
	else
		hud.moveFocus(-1)
	end
end)
router.on(r, "menuDown", function()
	if panel.isOpen() then
		panel.move(1)
	else
		hud.moveFocus(1)
	end
end)
router.on(r, "menuConfirm", function()
	if panel.isOpen() then
		panel.confirm()
	else
		hud.confirm()
	end
end)

input = touch.start(gui, {
	tap = function(pos: Vector2)
		if not snap or cam.view ~= "top" or hud.menuOpen() or panel.isOpen() then
			return
		end
		local ray = workspace.CurrentCamera:ScreenPointToRay(pos.X, pos.Y)
		if ray.Direction.Y < -0.01 then
			local hit = ray.Origin + ray.Direction * (-ray.Origin.Y / ray.Direction.Y)
			actAt(hit.X / 4, hit.Z / 4, true)
		end
	end,
	drag = function(d: Vector2)
		if not snap then
			return
		end
		if cam.view == "top" then
			local k = cam.tiles / math.max(workspace.CurrentCamera.ViewportSize.X, 1)
			rig.pan(cam, -d.X * k, d.Y * k, snap.members)
		else
			rig.look(cam, -d.X * 0.008, -d.Y * 0.006)
		end
	end,
	pinch = function(scale: number)
		if cam.view == "top" then
			rig.zoom(cam, cam.tiles / scale - cam.tiles)
		end
	end,
})

eventRemote.OnClientEvent:Connect(function(list: any)
	if type(list) ~= "table" then
		return
	end
	for _, e in list do
		if type(e) ~= "table" then
			continue
		end
		if e.type == "BuildInfo" then
			buildLabel.Text = tostring(e.label)
		elseif e.type == "Snapshot" then
			local first = snap == nil
			snap = e
			rigs.apply(views, e)
			if first then
				selected = e.controlled or e.members[1].id
				focusId = selected
				if not e.controlled then
					rig.setView(cam, "top")
					input.setStickVisible(false)
				end
			end
			refresh()
		elseif e.type == "Slots" then
			snap = nil
			rigs.apply(views, { speed = 0, members = {} })
			rigs.setCursor(views, nil, nil)
			hud.closeMenu()
			hud.root.Visible = false
			input.setStickVisible(false)
			showSave({ state = "hide" })
			panel.showSlots(e)
		elseif e.type == "WorldOpened" then
			panel.close()
			snap = nil
			sprint = false
			rig.reset(cam)
			cam.view, cam.lastDirect = "third", "third"
			hud.root.Visible = true
			input.setStickVisible(true)
		elseif e.type == "Goods" then
			panel.setGoods(e)
		elseif e.type == "SaveState" then
			showSave(e)
		elseif e.type == "Notice" then
			hud.notify(tostring(e.text))
		elseif e.type == "CommandRejected" or e.type == "OrderSkipped" then
			hud.notify(tostring(e.reason))
		end
	end
end)
send({ type = "RequestBuildInfo" })

local sentX, sentZ, sentSprint, sinceSend, sinceVis = 0, 0, false, 0, 0
local visible: { [string]: boolean } = {}
local wasPad = pad.using

RunService:BindToRenderStep("SystemLandsCamera", Enum.RenderPriority.Camera.Value + 1, function(dt: number)
	if not snap then
		return
	end
	if wasPad ~= pad.using then
		wasPad = pad.using
		refresh()
	end
	local menuOpen = hud.menuOpen() or panel.isOpen()
	local move: Vector2 = if menuOpen then Vector2.zero else gamepad.move(pad)
	if move.Magnitude == 0 and not menuOpen then
		move = input.stick
	end
	local wx, wz = blend.toWorld(cam.yaw, move.X, move.Y)

	if cam.view == "top" then
		rig.zoom(cam, pad.zoom * 12 * dt)
		rig.pan(cam, pad.right.X * 14 * dt, pad.right.Y * 14 * dt, snap.members)
		if pad.using then
			if pad.right.Magnitude > 0 then
				local ox, oz = blend.toWorld(cam.yaw, pad.right.X, pad.right.Y)
				reticle.move(cursor, ox * 1.4, oz * 1.4, dt, 16)
			end
			reticle.move(cursor, wx, wz, dt, cam.tiles)
			cursor.x, cursor.z = blend.clampPan(cursor.x, cursor.z, snap.members, 28)
			local px, pz = reticle.follow(cursor, cam.panX, cam.panZ, cam.tiles)
			if move.Magnitude > 0 and (px ~= 0 or pz ~= 0) then
				cam.panX, cam.panZ = blend.clampPan(cam.panX + px, cam.panZ + pz, snap.members, 24)
				cam.panned = true
			end
			rigs.setCursor(views, reticle.snapped(cursor.x, cursor.z))
		else
			rig.pan(cam, move.X * 12 * dt, move.Y * 12 * dt, snap.members)
			rigs.setCursor(views, nil, nil)
		end
	else
		rigs.setCursor(views, nil, nil)
		rig.look(cam, -pad.right.X * 2.5 * dt, pad.right.Y * 1.8 * dt)
		sinceSend += dt
		wx, wz = math.clamp(wx, -1, 1), math.clamp(wz, -1, 1)
		local changed = math.abs(wx - sentX) + math.abs(wz - sentZ) > 0.05 or sprint ~= sentSprint
		local stopped = wx == 0 and wz == 0 and (sentX ~= 0 or sentZ ~= 0)
		if stopped or (changed and sinceSend >= 0.1) then
			sentX, sentZ, sentSprint, sinceSend = wx, wz, sprint, 0
			send({ type = "Steer", dx = wx, dz = wz, sprint = sprint })
		end
	end
	if cam.view == "top" then
		sentX, sentZ, sentSprint = 0, 0, false
	end

	rigs.step(views, dt, selected, if cam.view == "first" then focusId else nil)
	local x, z = rigs.position(views, focusId)
	if x and z then
		rig.update(cam, x, z, dt)
		fadeOccluders(x, z, cam.view, dt)
	end

	sinceVis += dt
	if sinceVis > 1 then
		sinceVis = 0
		for _, m in snap.members do
			local v = rigs.onScreen(views, m.id)
			if (visible[m.id] == nil and not v) or (visible[m.id] ~= nil and visible[m.id] ~= v) then
				send({ type = "SetOnScreen", member = m.id, visible = v })
			end
			visible[m.id] = v
		end
	end
end)
