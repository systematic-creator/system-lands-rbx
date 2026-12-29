--!strict
-- Prototype HUD (B012): party portraits, action buttons, an Orders list and notices.
-- Touch targets are 48 px with 8 px spacing (spec 3.18).

local router = require(script.Parent.Parent.input.router)
local partybar = require(script.Parent.partybar)
local orderstrip = require(script.Parent.orderstrip)
local stealth = require(script.Parent.stealth)
local guide = require(script.Parent.guide)

local hud = {}

export type MenuItem = { label: string, action: string, arg: any? }

local function button(parent: Instance, text: string, w: number): TextButton
	local b = Instance.new("TextButton")
	b.Size = UDim2.fromOffset(w, 48)
	b.BackgroundColor3 = Color3.fromRGB(30, 34, 44)
	b.BackgroundTransparency = 0.1
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 16
	b.TextWrapped = true
	b.Text = text
	b.Selectable = false
	b.Parent = parent
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 8)
	c.Parent = b
	return b
end

local function text(parent: Instance, pos: UDim2, size: UDim2, anchor: Vector2): TextLabel
	local l = Instance.new("TextLabel")
	l.AnchorPoint = anchor
	l.Position = pos
	l.Size = size
	l.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
	l.BackgroundTransparency = 0.3
	l.TextColor3 = Color3.new(1, 1, 1)
	l.Font = Enum.Font.GothamMedium
	l.TextSize = 16
	l.TextWrapped = true
	l.Text = ""
	l.Parent = parent
	return l
end

function hud.new(gui: ScreenGui, r: router.Router, big: boolean): any
	local root = Instance.new("Frame")
	root.Name = "Hud"
	root.BackgroundTransparency = 1
	root.Size = UDim2.fromScale(1, 1)
	root.Parent = gui
	if big then
		local s = Instance.new("UIScale")
		s.Scale = 1.6
		s.Parent = root
		root.Size = UDim2.fromScale(1 / 1.6, 1 / 1.6)
	end

	local party = Instance.new("Frame")
	party.BackgroundTransparency = 1
	party.Position = UDim2.fromOffset(8, 52)
	party.Size = UDim2.fromOffset(150, 230)
	party.Parent = root
	local pl = Instance.new("UIListLayout")
	pl.Padding = UDim.new(0, 8)
	pl.SortOrder = Enum.SortOrder.LayoutOrder
	pl.Parent = party

	local bar = Instance.new("Frame")
	bar.BackgroundTransparency = 1
	bar.AnchorPoint = Vector2.new(1, 1)
	bar.Position = UDim2.new(1, -8, 1, -8)
	bar.Size = UDim2.fromOffset(4 * 88 - 8, 104)
	bar.Parent = root
	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.fromOffset(80, 48)
	grid.CellPadding = UDim2.fromOffset(8, 8)
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = bar

	local buttons: { [string]: TextButton } = {}
	local order = {
		"view",
		"pause",
		"orders",
		"inspect",
		"sneak",
		"sprint",
		"rotateRight",
		"zoomIn",
		"cancel",
	}
	local names: { [string]: string } = {
		view = "View",
		pause = "Pause",
		inspect = "Inspect",
		sneak = "Sneak",
		orders = "Orders",

		sprint = "Sprint",
		rotateRight = "Rotate",
		zoomIn = "Zoom",
		cancel = "Undo",
	}
	for i, a in order do
		local b = button(bar, names[a], 80)
		b.LayoutOrder = i
		b.Activated:Connect(function()
			router.fire(r, a)
		end)
		buttons[a] = b
	end

	local pack = button(root, "System", 110)
	pack.AnchorPoint = Vector2.new(1, 1)
	pack.Position = UDim2.new(1, -8, 1, -120)
	pack.Activated:Connect(function()
		router.fire(r, "pack")
	end)

	local menuButton = button(root, "Menu", 80)
	menuButton.AnchorPoint = Vector2.new(1, 1)
	menuButton.Position = UDim2.new(1, -126, 1, -120)
	menuButton.Activated:Connect(function()
		router.fire(r, "gameMenu")
	end)

	local act = button(root, "Interact", 136)
	act.AnchorPoint = Vector2.new(1, 1)
	act.Position = UDim2.new(1, -214, 1, -120)
	act.Visible = false
	act.Activated:Connect(function()
		router.fire(r, "interact")
	end)
	local go = button(root, "Start ambush", 136)
	go.AnchorPoint = Vector2.new(1, 1)
	go.Position = UDim2.new(1, -214, 1, -176)
	go.Visible = false
	go.Activated:Connect(function()
		router.fire(r, "ambushOp", "signal")
	end)
	local where = text(
		root,
		UDim2.new(0.5, 0, 0, if big then 62 else 80),
		UDim2.fromOffset(340, 44),
		Vector2.new(0.5, 0)
	)
	where.Visible = false
	local goal = text(
		root,
		UDim2.new(0.5, 0, 1, if big then -60 else -8),
		UDim2.fromOffset(300, 44),
		Vector2.new(0.5, 1)
	)
	goal.TextSize = 14
	goal.Visible = false
	local tip = text(
		root,
		UDim2.new(0.5, 0, 1, if big then -108 else -56),
		UDim2.fromOffset(300, 56),
		Vector2.new(0.5, 1)
	)
	tip.TextSize = 14
	tip.TextWrapped = true
	tip.Visible = false

	local status = text(
		root,
		UDim2.new(0.5, 0, 0, if big then 34 else 52),
		UDim2.fromOffset(320, 24),
		Vector2.new(0.5, 0)
	)
	-- Notices get their own slot under the area label and the order strip.
	local notice = text(
		root,
		UDim2.new(0.5, 0, 0, if big then 160 else 180),
		UDim2.fromOffset(340, 40),
		Vector2.new(0.5, 0)
	)
	notice.Visible = false
	local hint = text(root, UDim2.new(0.5, 0, 1, -8), UDim2.new(0.9, 0, 0, 48), Vector2.new(0.5, 1))
	hint.Visible = false

	local menu = Instance.new("Frame")
	menu.AnchorPoint = Vector2.new(0.5, 0.5)
	menu.Position = UDim2.fromScale(0.5, 0.55)
	menu.Size = UDim2.fromOffset(600, 286)
	menu.BackgroundColor3 = Color3.fromRGB(10, 10, 14)
	menu.BackgroundTransparency = 0.15
	menu.Active = true
	menu.Visible = false
	menu.ZIndex = 5
	menu.Parent = root
	local mg = Instance.new("UIGridLayout")
	mg.CellSize = UDim2.fromOffset(190, 48)
	mg.CellPadding = UDim2.fromOffset(8, 8)
	mg.FillDirection = Enum.FillDirection.Vertical
	mg.HorizontalAlignment = Enum.HorizontalAlignment.Center
	mg.VerticalAlignment = Enum.VerticalAlignment.Center
	mg.SortOrder = Enum.SortOrder.LayoutOrder
	mg.Parent = menu

	local portraits: { [string]: any } = {}
	local fills: { [string]: Frame } = {}
	local strip = text(
		root,
		UDim2.new(0.5, 0, 0, if big then 110 else 128),
		UDim2.fromOffset(340, 44),
		Vector2.new(0.5, 0)
	)
	strip.Visible = false
	local exposure = text(root, UDim2.new(0.5, 0, 0.5, 28), UDim2.fromOffset(300, 26), Vector2.new(0.5, 0))
	exposure.Visible = false
	notice.ZIndex = 3
	local allButton = button(party, "All", 140)
	allButton.LayoutOrder = 99
	allButton.Activated:Connect(function()
		router.fire(r, "all")
	end)

	local items: { MenuItem } = {}
	local itemButtons: { TextButton } = {}
	local focus = 1
	local noticeId = 0
	local api: any = { root = root }

	local function paint()
		for i, b in itemButtons do
			b.BackgroundColor3 = if i == focus
				then Color3.fromRGB(40, 100, 170)
				else Color3.fromRGB(30, 34, 44)
			b.Text = (if i == focus then "> " else "") .. items[i].label
		end
	end
	function api.menuOpen(): boolean
		return menu.Visible
	end
	function api.closeMenu()
		menu.Visible = false
	end
	function api.openMenu(list: { MenuItem })
		for _, b in itemButtons do
			b:Destroy()
		end
		table.clear(itemButtons)
		items = list
		focus = 1
		local wide = #list > 15
		menu.Size = UDim2.fromOffset(if wide then 700 else 600, 286)
		mg.CellSize = UDim2.fromOffset(if wide then 166 else 190, 48)
		for i, item in list do
			local b = button(menu, item.label, 190)
			b.LayoutOrder = i
			b.ZIndex = 6
			b.Activated:Connect(function()
				menu.Visible = false
				router.fire(r, item.action, item.arg)
			end)
			itemButtons[i] = b
		end
		paint()
		menu.Visible = true
	end
	function api.moveFocus(d: number)
		if #items == 0 then
			return
		end
		focus = (focus - 1 + d) % #items + 1
		paint()
	end
	function api.confirm()
		local item = items[focus]
		menu.Visible = false
		if item then
			router.fire(r, item.action, item.arg)
		end
	end
	function api.notify(msg: string, long: boolean?)
		noticeId += 1
		local mine = noticeId
		notice.Text = msg
		notice.Visible = true
		local _, breaks = string.gsub(msg, "\n", "")
		local rows = math.max(2, breaks + math.ceil(#msg / 44))
		notice.Size = UDim2.fromOffset(340, if long then math.min(rows, 6) * 20 else 40)
		task.delay(if long then 5 else 3, function()
			if noticeId == mine then
				notice.Visible = false
			end
		end)
	end
	function api.update(
		snap: any,
		selected: string,
		view: string,
		switches: number,
		usingPad: boolean,
		sprint: boolean
	)
		local top = view == "top"
		local cb = snap.combat
		local fight = cb ~= nil and cb.active
		local sv = snap.stealth
		local me = snap.controlled or (if selected == "all" then snap.members[1].id else selected)
		for i, m in snap.members do
			local b = portraits[m.id]
			if not b then
				b = button(party, m.name, 140)
				b.LayoutOrder = i
				local id = m.id
				b.Activated:Connect(function()
					router.fire(r, "select", id)
				end)
				portraits[m.id] = b
				local fill = Instance.new("Frame")
				fill.BorderSizePixel = 0
				fill.Position = UDim2.new(0, 6, 1, -5)
				fill.BackgroundColor3 = Color3.fromRGB(90, 210, 110)
				fill.Parent = b
				fills[m.id] = fill
			end
			local on = m.id == selected or selected == "all"
			local label, frac = partybar.entry(m, cb and cb.party[i], on, sv and sv.sneaking[m.id])
			b.Text = label
			fills[m.id].Visible = frac ~= nil
			fills[m.id].Size = UDim2.new(frac or 0, -12 * (frac or 0), 0, 4)
			b.BackgroundColor3 = if on then Color3.fromRGB(40, 100, 170) else Color3.fromRGB(30, 34, 44)
		end
		for id, b in portraits do
			local here = false
			for i, m in snap.members do
				if m.id == id then
					here = true
					b.LayoutOrder = i
				end
			end
			if not here then
				b:Destroy()
				portraits[id], fills[id] = nil, nil
			end
		end
		allButton.Visible = top
		local viewName = if top then "Top-down" elseif view == "first" then "First person" else "Third person"
		status.Text = string.format("%s  |  switches: %d", viewName, switches)
		bar.Visible = not usingPad
		pack.Visible = not usingPad
		menuButton.Visible = not usingPad
		local plan = orderstrip.text(snap, selected, view)
		strip.Visible = plan ~= nil
		strip.Text = plan or ""
		local seen = stealth.label(sv, me)
		exposure.Visible = seen ~= nil and (not top or (sv.carry ~= nil and sv.carry[me] ~= nil))
		exposure.Text = seen or ""
		buttons.sneak.Text = if sv and sv.sneaking[me] then "Sneak on" else "Sneak"
		local w = snap.world
		local prompt = (cb and cb.prompt) or (sv and sv.prompt) or (w and w.prompt)
		act.Visible = not usingPad and prompt ~= nil and not top
		act.Text = if cb and cb.prompt then "Interact" else stealth.button(sv)
		go.Visible = not usingPad
			and sv ~= nil
			and sv.plan ~= nil
			and sv.plan.live
			and sv.plan.mode == "signal"
		where.Visible = w ~= nil
		if w then
			local line = string.format(
				"%s [%s]  explored %d, seen %d",
				if w.inside then "Indoors" else w.biome,
				w.cell,
				w.explored,
				w.seen
			)
			if prompt then
				line ..= "\n" .. (if usingPad and not top then "A: " else "") .. prompt
			end
			where.Text = line
		end
		local story = snap.story
		local aim = story and story.goal
		goal.Visible = aim ~= nil and not fight
		if aim then
			goal.Text = if story.dir then string.format("%s (%s, %d)", aim, story.dir, story.dist) else aim
		end
		local lesson = guide.tip(story, usingPad)
		tip.Visible = lesson ~= nil
		if lesson then
			tip.Text = lesson
			tip.Size = UDim2.fromOffset(300, if story.offer then 84 else 56)
		end
		hint.Visible = usingPad
		hint.Text = if fight and not top
			then "X attack (hold: heavy)  B dodge  Hold RT block  A revive  LB/RB member  D-pad down pause  View: switch"
			elseif
				top
			then "A move/attack  B undo  X orders  Y inspect  R3 sneak  LB/RB member (both: all)  D-pad: down pause, left/right rotate, up System (hold: menu)  LT/RT zoom  View: switch"
			else "A interact  X attack  B dodge  Y inspect  RT orders  RT+X sneak  View: switch  R3: 1st/3rd  LB/RB member  D-pad: down pause, right speed, left sprint, up System (hold: menu)"
		buttons.pause.Text = if snap.speed == 0 then "Resume" else "Pause"
		buttons.sprint.Visible = not top
		buttons.sprint.Text = if sprint then "Sprint on" else "Sprint"
		buttons.rotateRight.Visible = top
		buttons.zoomIn.Visible = top
		buttons.cancel.Visible = top
	end
	return api
end

return hud
