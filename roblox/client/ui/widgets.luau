--!strict
-- Draws the top screen of a navigation stack (B038). Touch and controller share one layout.

local nav = require(script.Parent.nav)
local theme = require(script.Parent.theme)

local widgets = {}

local C: { [string]: Color3 } = {}
for k, c in theme.colors do
	C[k] = Color3.fromRGB(c[1], c[2], c[3])
end
local WHITE = Color3.new(1, 1, 1)

local function make(class: string, parent: Instance, z: number): any
	local o: any = Instance.new(class)
	o.BorderSizePixel = 0
	o.ZIndex = z
	o.Parent = parent
	return o
end

local function styled(o: any, bold: boolean?)
	o.TextColor3 = C.text
	o.Font = if bold then Enum.Font.GothamBold else Enum.Font.GothamMedium
	o.TextSize = theme.TEXT
	o.TextWrapped = true
	o.Text = ""
end

local function button(parent: Instance, z: number, fn: () -> ()): TextButton
	local b = make("TextButton", parent, z)
	styled(b)
	b.BackgroundColor3 = C.row
	b.Selectable = false
	b.AutoButtonColor = false
	b.Size = UDim2.new(1, -10, 0, theme.ROW)
	b.Activated:Connect(fn)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 6)
	c.Parent = b
	return b
end

-- Fixed heights keep scrolling predictable on every device.
function widgets.height(text: string, width: number, isButton: boolean): number
	local perLine = math.max(10, math.floor((width - 24) / 9.5))
	local lines = 0
	for part in string.gmatch(text .. "\n", "(.-)\n") do
		lines += math.max(1, math.ceil(#part / perLine))
	end
	return math.max(if isButton then theme.ROW else 24, lines * 20 + (if isButton then 20 else 6))
end

-- footer: extra controls for the header, { text, act }.
function widgets.new(gui: ScreenGui, n: nav.Nav, big: boolean, footer: () -> { nav.Row }): any
	local api: any = { pad = false }
	local scale = if big then theme.scale(true, workspace.CurrentCamera.ViewportSize.Y) else 1
	local frame = make("Frame", gui, 20)
	frame.Name = "SystemMenu"
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.BackgroundColor3 = C.panel
	frame.BackgroundTransparency = 0.03
	frame.Active = true
	frame.Visible = false
	if scale ~= 1 then
		local s = Instance.new("UIScale")
		s.Scale = scale
		s.Parent = frame
	end
	local width, height = 720, 400

	local function layout()
		local size = gui.AbsoluteSize
		local availW, availH = size.X / scale, size.Y / scale
		if availW < 100 or availH < 100 then
			availW, availH = 800, 400
		end
		width = math.min(availW - 16, 820)
		height = math.min(availH - 12, 640)
		frame.Size = UDim2.fromOffset(width, height)
	end
	layout()

	local title = make("TextLabel", frame, 21)
	styled(title, true)
	title.TextSize = 18
	title.BackgroundTransparency = 1
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Position = UDim2.fromOffset(12, 6)
	title.Size = UDim2.new(1, -380, 0, 48)

	local head = make("Frame", frame, 21)
	head.BackgroundTransparency = 1
	head.AnchorPoint = Vector2.new(1, 0)
	head.Position = UDim2.new(1, -8, 0, 6)
	head.Size = UDim2.fromOffset(360, 48)
	local hl = Instance.new("UIListLayout")
	hl.FillDirection = Enum.FillDirection.Horizontal
	hl.HorizontalAlignment = Enum.HorizontalAlignment.Right
	hl.Padding = UDim.new(0, 8)
	hl.SortOrder = Enum.SortOrder.LayoutOrder
	hl.Parent = head

	local tabs = make("Frame", frame, 21)
	tabs.BackgroundTransparency = 1
	tabs.Position = UDim2.fromOffset(8, 62)
	tabs.Size = UDim2.new(1, -16, 0, 48)

	local mapBox = make("Frame", frame, 21)
	mapBox.BackgroundColor3 = Color3.fromRGB(6, 7, 10)
	mapBox.Visible = false

	local scroll = make("ScrollingFrame", frame, 21)
	scroll.BackgroundTransparency = 1
	scroll.ScrollBarThickness = 6
	scroll.ScrollingDirection = Enum.ScrollingDirection.Y
	scroll.Selectable = false
	scroll.CanvasSize = UDim2.new()

	local owned: { Instance } = {}
	local rows: { any } = {}
	local screen: nav.Screen = { title = "", rows = {} }
	local viewH = 200
	local message: string? = nil
	local messageId = 0

	local function keep<T>(o: T): T
		table.insert(owned, o :: any)
		return o
	end

	local function paint()
		local e = nav.top(n)
		if not e then
			return
		end
		for i, r in rows do
			local on = api.pad and i == e.focus
			local row = screen.rows[i]
			if row.act then
				r.o.Text = (if on then "> " else "") .. row.text
				r.o.BackgroundColor3 = if on
					then C.focus
					elseif row.style == "danger" then C.danger
					elseif row.style == "on" then Color3.fromRGB(40, 90, 60)
					else C.row
			else
				r.o.BackgroundTransparency = if on then 0.4 else 1
				r.o.BackgroundColor3 = C.focus
			end
		end
	end

	local function reveal()
		local e = nav.top(n)
		local r = e and rows[e.focus]
		if not r then
			return
		end
		local y = scroll.CanvasPosition.Y / scale
		if r.y < y then
			y = r.y
		elseif r.y + r.h > y + viewH then
			y = r.y + r.h - viewH
		end
		scroll.CanvasPosition = Vector2.new(0, math.max(0, y) * scale)
	end

	local function drawMap(g: any, top: number): number
		local side = math.min(viewH, math.floor(width * 0.42))
		local cell = math.max(2, math.floor(side / math.max(g.width, g.height, 1)))
		mapBox.Position = UDim2.fromOffset(8, top)
		mapBox.Size = UDim2.fromOffset(cell * g.width, cell * g.height)
		mapBox.Visible = true
		for _, c in g.cells do
			local f = keep(make("Frame", mapBox, 22))
			f.Position = UDim2.fromOffset(c.cx * cell, c.cz * cell)
			f.Size = UDim2.fromOffset(cell - 1, cell - 1)
			local col = c.color or { 120, 120, 120 }
			f.BackgroundColor3 = Color3.fromRGB(col[1], col[2], col[3])
			f.BackgroundTransparency = if c.state >= 3 then 0 elseif c.state == 2 then 0.5 else 0.75
		end
		local me = keep(make("TextLabel", mapBox, 23))
		styled(me, true)
		me.Text = "@"
		me.TextStrokeTransparency = 0
		me.BackgroundTransparency = 1
		me.AnchorPoint = Vector2.new(0.5, 0.5)
		me.Position = UDim2.fromOffset((g.cx + 0.5) * cell, (g.cz + 0.5) * cell)
		me.Size = UDim2.fromOffset(20, 20)
		return cell * g.width + 8
	end

	-- Front view of a block figure, drawn back to front.
	local function drawFigure(blocks: { any }, top: number): number
		local h = math.min(viewH, 320)
		local w = math.min(math.floor(width * 0.26), math.floor(h * 0.7))
		local k = math.min((h - 16) / 6.2, (w - 8) / 2.8)
		mapBox.Position = UDim2.fromOffset(8, top)
		mapBox.Size = UDim2.fromOffset(w, h)
		mapBox.Visible = true
		local list = table.clone(blocks)
		table.sort(list, function(a, b)
			return a.z - a.d / 2 > b.z - b.d / 2
		end)
		for i, b in list do
			local f = keep(make("Frame", mapBox, 22 + i))
			f.Position = UDim2.fromOffset(w / 2 - (b.x + b.w / 2) * k, h - 8 - (b.y + b.h / 2) * k)
			f.Size = UDim2.fromOffset(math.ceil(b.w * k), math.ceil(b.h * k))
			f.BackgroundColor3 = Color3.fromRGB(b.c[1], b.c[2], b.c[3])
		end
		return w + 8
	end

	local lastEntry: any = nil
	local lastTab = 0
	local field: any = nil
	function api.render()
		field = nil -- destroying a focused field must not submit it
		for _, o in owned do
			o:Destroy()
		end
		table.clear(owned)
		table.clear(rows)
		local e = nav.top(n)
		frame.Visible = e ~= nil
		if not e then
			lastEntry, message = nil, nil
			return
		end
		layout()
		screen = e.build()
		local fresh = e ~= lastEntry or e.tab ~= lastTab
		lastEntry, lastTab = e, e.tab
		if fresh and e.focus == 1 then
			-- Start on the first control when it is near the top.
			for i, row in screen.rows do
				if row.act then
					if i <= 4 then
						e.focus = i
					end
					break
				end
			end
		end
		e.focus = math.clamp(e.focus, 1, math.max(1, #screen.rows))
		title.Text = message or screen.title
		title.TextColor3 = if message then C.accent else C.text

		local controls = footer()
		if screen.head then
			for _, c in screen.head do
				table.insert(controls, c)
			end
		end
		table.insert(controls, {
			text = screen.back or (if #n.stack > 1 then "Back" else "Close"),
			act = function()
				nav.pop(n)
			end,
		})
		local used = 0
		for i, c in controls do
			local w = math.max(80, #c.text * 10 + 24)
			local b = keep(button(head, 22, c.act :: () -> ()))
			b.LayoutOrder = i
			b.Size = UDim2.fromOffset(w, 48)
			b.Text = c.text
			used += w + 8
		end
		title.Size = UDim2.new(1, -used - 28, 0, 48)

		local top = 62
		local list = screen.tabs
		tabs.Visible = list ~= nil
		if list then
			local w = (width - 16 - 8 * (#list - 1)) / #list
			for i, name in list do
				local b = keep(button(tabs, 22, function()
					e.tab, e.focus = i, 1
					n.changed()
				end))
				b.Position = UDim2.fromOffset((i - 1) * (w + 8), 0)
				b.Size = UDim2.fromOffset(w, 48)
				b.Text = if i == screen.tab then "[" .. name .. "]" else name
				b.BackgroundColor3 = if i == screen.tab then C.focus else C.row
			end
			top += 56
		end
		viewH = math.max(60, height - top - 8)
		mapBox.Visible = false
		local left = if screen.grid
			then drawMap(screen.grid, top)
			elseif screen.figure then drawFigure(screen.figure, top)
			else 0
		local listW = width - 16 - left
		scroll.Position = UDim2.fromOffset(8 + left, top)
		scroll.Size = UDim2.fromOffset(listW, viewH)

		local y = 0
		for i, row in screen.rows do
			local act = row.act
			local step = row.step
			local inset = if step then 112 else 0
			local h = widgets.height(row.text, listW - inset, act ~= nil)
			local o
			local done = row.input
			if done then
				o = keep(make("TextBox", scroll, 22))
				styled(o)
				o.BackgroundColor3 = C.row
				o.ClearTextOnFocus = false
				o.PlaceholderText = row.text
				o.FocusLost:Connect(function()
					if field == o then
						field = nil
						done(o.Text)
					end
				end)
				field = o
			elseif act then
				o = keep(button(scroll, 22, function()
					e.focus = i
					act()
				end))
			else
				o = keep(make("TextLabel", scroll, 22))
				styled(o, row.style == "head")
				o.Text = row.text
				o.TextXAlignment = Enum.TextXAlignment.Left
				o.TextColor3 = if row.style == "head"
					then C.accent
					elseif row.style == "muted" then C.muted
					else WHITE
			end
			o.Position = UDim2.fromOffset(0, y)
			o.Size = UDim2.new(1, -10 - inset, 0, h)
			if step then
				for j, d in { -1, 1 } do
					local b = keep(button(scroll, 22, function()
						e.focus = i
						step(d)
					end))
					b.Name = if d < 0 then "Less" else "More"
					b.Text = if d < 0 then "-" else "+"
					b.TextSize = 22
					b.Position = UDim2.new(1, -10 - 48 - (2 - j) * 56, 0, y)
					b.Size = UDim2.fromOffset(48, h)
				end
			end
			if row.fill then
				local f = keep(make("Frame", scroll, 23))
				f.Position = UDim2.fromOffset(4, y + h - 4)
				f.Size = UDim2.new(row.fill, -18 * row.fill, 0, 4)
				f.BackgroundColor3 = C.good
			end
			rows[i] = { o = o, y = y, h = h }
			y += h + (if act then 8 else 4)
		end
		scroll.CanvasSize = UDim2.fromOffset(0, y)
		if fresh then
			scroll.CanvasPosition = Vector2.zero
		end
		paint()
		if api.pad then
			reveal()
		end
		if field then
			field:CaptureFocus()
		end
	end

	-- D-pad left and right adjust a stepper row. Returns false when the row has none.
	function api.step(d: number): boolean
		local e = nav.top(n)
		local row = e and screen.rows[e.focus]
		if row and row.step then
			row.step(d)
			return true
		end
		return false
	end

	function api.move(d: number)
		local e = nav.top(n)
		if e then
			nav.move(e, #screen.rows, d)
			paint()
			reveal()
		end
	end
	function api.tab(d: number)
		local e = nav.top(n)
		if e and screen.tabs then
			nav.switch(e, #screen.tabs, d)
			n.changed()
		end
	end
	function api.confirm()
		local e = nav.top(n)
		local row = e and screen.rows[e.focus]
		if row and row.act then
			row.act()
		end
	end
	function api.flash(text: string)
		messageId += 1
		local mine = messageId
		message = text
		title.Text = text
		title.TextColor3 = C.accent
		task.delay(3, function()
			if messageId == mine and message then
				message = nil
				title.Text = screen.title
				title.TextColor3 = C.text
			end
		end)
	end
	return api
end

return widgets
