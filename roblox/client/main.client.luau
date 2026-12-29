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
local telegraph = require(here.render.telegraph)
local predict = require(here.predict)
local combatHud = require(here.ui.combat_hud)
local guard = require(ReplicatedStorage:WaitForChild("Shared").core.guard)
local devConsole = require(here.ui.dev_console)
local wiringUi = require(here.wiring_ui)
local stealthUi = require(here.ui.stealth)
local guideUi = require(here.ui.guide)
local plates = require(here.render.plates)

local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local gui = Instance.new("ScreenGui")
gui.Name = "SystemLands"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
gui.Parent = playerGui

local buildLabel = Instance.new("TextLabel")
buildLabel.Name = "BuildLabel"
buildLabel.Position = UDim2.fromOffset(16, 10)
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
perf.Position = UDim2.new(1, -16, 0, 10)
local perfScale = Instance.new("UIScale")
perfScale.Scale = if GuiService:IsTenFootInterface() then 1.3 else 0.75
perfScale.Parent = perf

local g = guard.new()
g.sink = function(e)
	warn(string.format("[System Lands] %s: %s", e.system, e.message))
end
local devLog = devConsole.new(gui, GuiService:IsTenFootInterface())
game:GetService("ScriptContext").Error:Connect(function(message)
	guard.record(g, "script", message)
end)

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
local fightView = telegraph.new()
local overhead = plates.new(gui)
local lead = predict.new()

local usingPad: () -> boolean = function()
	return false
end
local menus = wiringUi.new(gui, GuiService:IsTenFootInterface(), {
	send = send,
	snap = function()
		return snap
	end,
	focus = function()
		return focusId
	end,
	guard = function(name, fn)
		return guard.call(g, name, fn)
	end,
	pad = function()
		return usingPad()
	end,
})
panel.create = menus.create

local r = router.new(function(): string
	if devLog.isOpen() or panel.isOpen() or menus.isOpen() or (hud and hud.menuOpen()) then
		return "menu"
	end
	return if cam.view == "top" then "top" else "direct"
end)
r.onError = function(action, err)
	guard.record(g, "input " .. action, err)
end
hud = hudProto.new(gui, r, GuiService:IsTenFootInterface())
local function entry(label: string, fn: () -> ()): any
	return {
		label = label,
		fn = function()
			panel.close()
			fn()
		end,
	}
end
panel.extra = function()
	local list: { any } = {
		entry("Companion behavior", function()
			menus.behavior()
		end),
		entry("World rules", menus.rules),
		entry("Settings", menus.settings),
		entry("Field Guide", menus.guide),
		{
			label = "Dev console",
			fn = function()
				panel.close()
				devLog.toggle()
			end,
		},
	}
	local story = snap and snap.story
	if story and story.guide ~= nil then
		table.insert(
			list,
			2,
			entry(if story.guide then "Skip guidance" else "Turn guidance on", function()
				send({ type = "Guide", op = if story.guide then "skip" else "resume" })
			end)
		)
	end
	return list
end
local pad = gamepad.start(r)
usingPad = function()
	return pad.using
end
local chud = combatHud.new(hud.root, r)
hud.root.Visible = false

local function refresh()
	if snap then
		setBanner(snap.elapsed, snap.speed)
		hud.update(snap, selected, cam.view, cam.switches, pad.using, sprint)
		chud.update(snap, cam.view, pad.using)
		guard.call(g, "menus", menus.update, snap, cam.view, focusId, pad.using)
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

local function order(kind: string, x: number?, z: number?, target: string?)
	-- While paused, orders queue up as a plan. Otherwise a new order replaces the current one.
	send({
		type = "IssueOrder",
		member = selected,
		kind = kind,
		x = x,
		z = z,
		target = target,
		append = snap.speed == 0,
	})
end

local function fighting(): boolean
	return snap ~= nil and snap.combat ~= nil and snap.combat.active
end

local aiming = false -- the next top-down pick is a distraction
local function actAt(x: number, z: number, allowPick: boolean)
	if aiming then
		aiming = false
		send({ type = "StealthAct", kind = "Distract", member = focusId, x = x, z = z })
		return
	end
	if snap.combat then
		local downed, foes = {}, {}
		for i, m in snap.combat.party do
			if m.state == "down" then
				table.insert(downed, snap.members[i])
			end
		end
		for _, f in snap.combat.foes do
			if f.hostile and f.state == "up" then
				table.insert(foes, f)
			end
		end
		local ally = reticle.pick(downed, x, z, 1)
		if ally and ally ~= selected then
			order("Revive", nil, nil, ally)
			return
		end
		local foe = reticle.pick(foes, x, z, 1.3)
		if foe then
			order("Attack", nil, nil, foe)
			return
		end
	end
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
		local m = member(focusId) or snap.members[1]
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
local function sneaking(): boolean
	local sv = snap.stealth
	local who = snap.controlled or focusId
	return sv ~= nil and sv.sneaking[who] == true
end
on("sneak", function()
	local now = not sneaking()
	if now then
		sprint = false
	end
	send({
		type = "SetSneak",
		member = if cam.view == "top" then selected else (snap.controlled or focusId),
		on = now,
	})
	hud.notify(if now then "Sneaking" else "Stopped sneaking")
end)
on("inspect", function()
	menus.inspect()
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
local zoomDir = -1
on("zoomIn", function()
	local before = cam.tiles
	rig.zoom(cam, 6 * zoomDir)
	if cam.tiles == before then
		zoomDir = -zoomDir
		rig.zoom(cam, 6 * zoomDir)
	end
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
	if devLog.isOpen() then
		devLog.toggle()
	elseif panel.isOpen() then
		panel.back()
	elseif menus.isOpen() then
		menus.back()
	elseif not snap then
		return
	elseif hud.menuOpen() then
		hud.closeMenu()
	elseif aiming then
		aiming = false
		hud.notify("Cancelled")
	elseif cam.view == "top" then
		send({ type = if snap.speed == 0 then "UndoOrder" else "ClearOrders", member = selected })
	else
		router.fire(r, "dodge")
	end
end)

-- Direct combat. A press held for 0.35 s becomes a heavy attack.
local attackAt: number? = nil
local blocking = false
local steerX, steerZ = 0, 0
local trigger: string? = nil -- "armed" while RT is held outside combat, "used" after RT + X
on("attackDown", function()
	if trigger then
		if trigger == "armed" then
			trigger = "used"
			router.fire(r, "sneak")
		end
		return
	end
	if cam.view ~= "top" and snap.speed == 0 and pad.using and r.mode() ~= "menu" then
		router.fire(r, "orders")
		return
	end
	if cam.view ~= "top" and r.mode() ~= "menu" then
		attackAt = os.clock()
	end
end)
router.on(r, "attackUp", function()
	local at = attackAt
	attackAt = nil
	if at and snap and cam.view ~= "top" then
		send({ type = "Attack", heavy = os.clock() - at >= 0.35 })
	end
end)
on("dodge", function()
	if cam.view ~= "top" then
		send({ type = "Dodge", dx = steerX, dz = steerZ })
	end
end)
on("blockDown", function()
	if cam.view ~= "top" and r.mode() ~= "menu" then
		blocking = true
		send({ type = "Block", on = true })
	end
end)
router.on(r, "releaseAll", function()
	attackAt, trigger = nil, nil
	router.fire(r, "blockUp")
end)
router.on(r, "blockUp", function()
	if blocking then
		blocking = false
		if snap then
			send({ type = "Block", on = false })
		end
	end
end)

on("behavior", function()
	menus.behavior(if cam.view == "top" then selected else nil)
end)
on("tests", function()
	local list: { any } = {}
	if snap and snap.story then
		table.insert(list, { label = "Road ambush (Observation 1)", action = "test", arg = "road1" })
		table.insert(list, { label = "Road ambush (Observation 6)", action = "test", arg = "road6" })
	end
	for _, e in
		{
			{ "Lone hound", "lone" },
			{ "Lone guard", "guard" },
			{ "Guard pair", "pair" },
			{ "Hound pack", "hounds" },
			{ "Barkcutters", "cutters" },
			{ "Mossbell", "mossbell" },
			{ "Down an ally", "down" },
			{ "Wipe party", "wipe" },
			{ "Heal party", "heal" },
			{ "Stress crowd", "crowd" },
		}
	do
		table.insert(list, { label = e[1], action = "test", arg = e[2] })
	end
	table.insert(list, { label = "Close", action = "noop" })
	hud.openMenu(list)
end)
on("test", function(kind)
	send({ type = "TestFight", kind = kind })
end)

-- RT opens Orders when let go, so RT + X can toggle sneaking.
on("orders", function()
	if cam.view ~= "top" and pad.using and pad.keys.ButtonR2 then
		if fighting() then
			router.fire(r, "blockDown")
		else
			trigger = "armed"
		end
		return
	end
	router.fire(r, "openOrders")
end)
router.on(r, "ordersUp", function()
	local was = trigger
	trigger = nil
	router.fire(r, "blockUp")
	if was == "armed" and snap and r.mode() ~= "menu" then
		router.fire(r, "openOrders")
	end
end)
on("openOrders", function()
	local list: { any } = {
		{ label = "Follow", action = "order", arg = "Follow" },
		{ label = "Hold", action = "order", arg = "Hold" },
		{ label = "Clear orders", action = "clear" },
		{ label = "Change speed", action = "speed" },
		{ label = "Reset camera", action = "resetCam" },
	}
	if
		cam.view == "top" and ((snap.world and snap.world.prompt) or (snap.stealth and snap.stealth.prompt))
	then
		table.insert(list, 1, { label = "Leader: interact", action = "interact" })
	end
	if cam.view ~= "top" then
		table.remove(list, 1)
		table.remove(list, 1)
		table.insert(list, 1, { label = "All follow", action = "allFollow" })
		table.insert(list, 2, { label = "All hold", action = "allHold" })
	end
	if snap.combat then
		local who = if cam.view == "top" then "" else "All "
		table.insert(list, 1, { label = who .. "Attack", action = "fightOrder", arg = "Attack" })
		table.insert(list, 2, { label = who .. "Revive", action = "fightOrder", arg = "Revive" })
		table.insert(list, 3, { label = who .. "Retreat", action = "fightOrder", arg = "Retreat" })
		table.insert(list, { label = "Companion behavior", action = "behavior" })
		table.insert(list, { label = "Test fights", action = "tests" })
	end
	local extra = stealthUi.orders(snap.stealth, snap.controlled or focusId)
	for i, e in extra do
		table.insert(list, i, e)
	end
	for i, e in guideUi.orders(snap.story) do
		table.insert(list, i, e)
	end
	if cam.view ~= "top" and not pad.using then
		table.insert(list, { label = "1st / 3rd person", action = "toggleFirst" })
	end
	table.insert(list, { label = "Close", action = "noop" })
	hud.openMenu(list)
end)
on("stealthAct", function(kind)
	if kind == "Distract" and cam.view == "top" then
		aiming = true
		hud.notify(if pad.using then "Aim and press A to toss a pebble" else "Tap where to toss a pebble")
		return
	end
	send({ type = "StealthAct", kind = kind, member = snap.controlled or focusId })
end)
on("guide", function(op)
	send({ type = "Guide", op = op })
end)
on("ambush", function()
	menus.ambush()
end)
on("ambushOp", function(op)
	send({ type = "Ambush", op = op })
end)
on("fightOrder", function(kind)
	if cam.view == "top" then
		order(kind :: string)
	else
		send({ type = "IssueOrder", member = "all", kind = kind })
	end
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
	menus.open(1)
end)
-- Holding D-pad up opens the game menu (D63).
on("gameMenu", function()
	panel.openGameMenu()
end)
router.on(r, "menuUp", function()
	if panel.isOpen() then
		panel.move(-1)
	elseif menus.isOpen() then
		menus.move(-1)
	else
		hud.moveFocus(-1)
	end
end)
router.on(r, "menuDown", function()
	if panel.isOpen() then
		panel.move(1)
	elseif menus.isOpen() then
		menus.move(1)
	else
		hud.moveFocus(1)
	end
end)
router.on(r, "menuConfirm", function()
	if devLog.isOpen() then
		devLog.toggle()
	elseif panel.isOpen() then
		panel.confirm()
	elseif menus.isOpen() then
		menus.confirm()
	else
		hud.confirm()
	end
end)

for action, fn in
	{
		tabPrev = function()
			menus.tab(-1)
		end,
		tabNext = function()
			menus.tab(1)
		end,
		sidePrev = function()
			menus.side(-1)
		end,
		sideNext = function()
			menus.side(1)
		end,
		memberPrev = function()
			menus.member(-1)
		end,
		memberNext = function()
			menus.member(1)
		end,
		menuPause = function()
			menus.pause()
		end,
	} :: { [string]: () -> () }
do
	router.on(r, action, function()
		if menus.isOpen() and not devLog.isOpen() then
			fn()
		end
	end)
end

input = touch.start(gui, {
	tap = function(pos: Vector2)
		if not snap or cam.view ~= "top" or r.mode() == "menu" then
			return
		end
		local ray = workspace.CurrentCamera:ScreenPointToRay(pos.X, pos.Y)
		if ray.Direction.Y < -0.01 then
			local hit = ray.Origin + ray.Direction * (-ray.Origin.Y / ray.Direction.Y)
			actAt(hit.X / 4, hit.Z / 4, true)
		end
	end,
	drag = function(d: Vector2)
		if not snap or r.mode() == "menu" then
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

local sentX, sentZ, sentSprint, sinceSend, sinceVis = 0, 0, false, 0, 0
local visible: { [string]: boolean } = {}
local heard = false

local function handle(e: any)
	do
		if e.type == "BuildInfo" then
			buildLabel.Text = tostring(e.label)
		elseif e.type == "Snapshot" then
			if type(e.members) ~= "table" or #e.members == 0 then
				return
			end
			local first = snap == nil
			snap = e
			guard.call(g, "rigs", rigs.apply, views, e, selected)
			guard.call(g, "combat view", telegraph.apply, fightView, e, views)
			if not member(focusId) then
				focusId = e.members[1].id
				if selected ~= "all" then
					selected = focusId
				end
			end
			if first then
				heard = true
				if e.story == nil then
					hud.notify(
						"This world was made before the opening. Start a new world from the game menu to play it.",
						true
					)
				end
				sentX, sentZ, sentSprint = 0, 0, false
				table.clear(visible)
				hud.root.Visible = true
				if e.controlled then
					input.setStickVisible(true)
				end
				selected = e.controlled or e.members[1].id
				focusId = selected
				if not e.controlled then
					rig.setView(cam, "top")
					input.setStickVisible(false)
				end
			end
			refresh()
		elseif e.type == "Slots" then
			heard = true
			snap = nil
			rigs.apply(views, { speed = 0, members = {} })
			telegraph.apply(fightView, { speed = 0 }, views)
			chud.edges(nil)
			menus.reset()
			predict.reset(lead)
			attackAt, blocking = nil, false
			rigs.setCursor(views, nil, nil)
			hud.closeMenu()
			hud.root.Visible = false
			input.setStickVisible(false)
			showSave({ state = "hide" })
			panel.showSlots(e)
		elseif e.type == "WorldOpened" then
			panel.close()
			menus.reset()
			snap = nil
			sprint = false
			rig.reset(cam)
			cam.view, cam.lastDirect = "third", "third"
			hud.root.Visible = true
			input.setStickVisible(true)
		elseif e.type == "Goods" then
			menus.goods(e)
		elseif e.type == "Sheet" then
			menus.sheet(e)
		elseif e.type == "SaveState" then
			showSave(e)
		elseif e.type == "Hit" or e.type == "Miss" then
			telegraph.event(fightView, e, views)
		elseif e.type == "Notice" then
			hud.notify(tostring(e.text), e.long)
			menus.log(tostring(e.text))
		elseif e.type == "DevLog" then
			devLog.setServer(e.lines or {}, e.total or 0)
		elseif e.type == "CombatEnd" then
			sentX, sentZ = 0, 0 -- the server may have cleared steering
		elseif e.type == "CommandRejected" or e.type == "OrderSkipped" then
			panel.failed(tostring(e.reason))
			menus.failed(tostring(e.reason))
			hud.notify(tostring(e.reason))
		end
	end
end

eventRemote.OnClientEvent:Connect(function(list: any)
	if type(list) ~= "table" then
		return
	end
	for _, e in list do
		if type(e) == "table" then
			guard.call(g, "event", handle, e)
		end
	end
end)

send({ type = "RequestBuildInfo" })
task.spawn(function()
	local tries = 0
	while not heard do
		task.wait(4)
		if heard then
			break
		end
		tries += 1
		if tries == 4 then
			guard.record(g, "connect", "The server is slow to answer. Still trying.")
		end
		send({ type = "RequestBuildInfo" })
	end
end)
task.spawn(function()
	local shown = 0
	while true do
		task.wait(0.5)
		if g.version ~= shown then
			shown = g.version
			devLog.setClient(guard.lines(g, 8), g.total)
		end
	end
end)
local wasPad = pad.using

local function frame(dt: number)
	if not snap then
		return
	end
	if wasPad ~= pad.using then
		wasPad = pad.using
		refresh()
	end
	local menuOpen = r.mode() == "menu"
	local move: Vector2 = if menuOpen then Vector2.zero else gamepad.move(pad)
	if move.Magnitude == 0 and not menuOpen then
		move = input.stick
	end
	local wx, wz = blend.toWorld(cam.yaw, move.X, move.Y)

	if cam.view == "top" then
		local right = if menuOpen then Vector2.zero else pad.right
		rig.zoom(cam, if menuOpen then 0 else pad.zoom * 12 * dt)
		rig.pan(cam, right.X * 14 * dt, right.Y * 14 * dt, snap.members)
		if pad.using then
			if right.Magnitude > 0 then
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
		if not menuOpen then
			rig.look(cam, -pad.right.X * 2.5 * dt, pad.right.Y * 1.8 * dt)
		end
		sinceSend += dt
		wx, wz = math.clamp(wx, -1, 1), math.clamp(wz, -1, 1)
		steerX, steerZ = wx, wz
		if attackAt and os.clock() - attackAt >= 0.35 then
			attackAt = nil
			send({ type = "Attack", heavy = true })
		end
		local changed = math.abs(wx - sentX) + math.abs(wz - sentZ) > 0.05 or sprint ~= sentSprint
		local stopped = wx == 0 and wz == 0 and (sentX ~= 0 or sentZ ~= 0)
		-- Repeat now and then so a dropped message cannot leave the character stuck or drifting.
		local refreshDue = sinceSend >= (if wx ~= 0 or wz ~= 0 then 1 else 3)
		if stopped or (changed and sinceSend >= 0.1) or refreshDue then
			sentX, sentZ, sentSprint, sinceSend = wx, wz, sprint, 0
			send({ type = "Steer", dx = wx, dz = wz, sprint = sprint })
		end
	end
	if cam.view == "top" then
		sentX, sentZ, sentSprint = 0, 0, false
	end

	local me
	if cam.view ~= "top" and snap.speed > 0 and snap.combat then
		for i, m in snap.combat.party do
			if m.id == snap.controlled and m.state == "up" and not m.act and not m.stun then
				me = m
				local ox, oz = predict.step(lead, steerX, steerZ, m.speed, snap.members[i].moving, dt)
				rigs.lead(views, m.id, ox, oz)
			end
		end
	end
	if not me then
		predict.reset(lead)
		rigs.lead(views, nil, 0, 0)
	end
	guard.frame(g, "combat view", telegraph.step, fightView, dt)
	guard.frame(g, "edge markers", chud.edges, snap)
	guard.frame(g, "rigs", rigs.step, views, dt, selected, if cam.view == "first" then focusId else nil)
	guard.frame(
		g,
		"overhead labels",
		plates.step,
		overhead,
		fightView,
		views,
		if cam.view == "first" then focusId else nil,
		dt
	)
	local x, z = rigs.position(views, focusId)
	if x and z then
		rig.update(cam, x, z, dt)
		guard.frame(g, "occlusion", fadeOccluders, x, z, cam.view, dt)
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
end

RunService:BindToRenderStep("SystemLandsCamera", Enum.RenderPriority.Camera.Value + 1, function(dt: number)
	guard.frame(g, "frame", frame, dt)
end)
