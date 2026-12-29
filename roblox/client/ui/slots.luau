--!strict
-- World slot menu and a simple item panel (B022). Works with touch and with a controller.

local slotsUi = {}

type Item = { label: string, fn: () -> (), danger: boolean? }

function slotsUi.new(gui: ScreenGui, send: (any) -> (), big: boolean): any
	local frame = Instance.new("Frame")
	frame.Name = "SlotsPanel"
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.Size = UDim2.new(0, 460, 0.9, 0)
	frame.BackgroundColor3 = Color3.fromRGB(14, 16, 22)
	frame.BackgroundTransparency = 0.05
	frame.Active = true
	frame.Visible = false
	frame.ZIndex = 20
	frame.Parent = gui
	if big then
		local s = Instance.new("UIScale")
		s.Scale = 1.6
		s.Parent = frame
		frame.Size = UDim2.new(0, 460, 0.55, 0)
	end
	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -16, 0, 56)
	title.Position = UDim2.fromOffset(8, 4)
	title.BackgroundTransparency = 1
	title.TextColor3 = Color3.new(1, 1, 1)
	title.Font = Enum.Font.GothamBold
	title.TextSize = 18
	title.TextWrapped = true
	title.ZIndex = 21
	title.Parent = frame
	local scroll = Instance.new("ScrollingFrame")
	scroll.Position = UDim2.fromOffset(10, 64)
	scroll.Size = UDim2.new(1, -20, 1, -72)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.CanvasSize = UDim2.new()
	scroll.ScrollBarThickness = 6
	scroll.Selectable = false
	scroll.ZIndex = 21
	scroll.Parent = frame
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 8)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = scroll

	local api: any = { kind = nil }
	local items: { Item } = {}
	local buttons: { TextButton } = {}
	local focus = 1
	local back: (() -> ())? = nil

	local function paint()
		for i, b in buttons do
			local on = i == focus
			b.Text = (if on then "> " else "") .. items[i].label
			b.BackgroundColor3 = if items[i].danger
				then (if on then Color3.fromRGB(190, 50, 50) else Color3.fromRGB(110, 35, 35))
				else (if on then Color3.fromRGB(40, 100, 170) else Color3.fromRGB(36, 40, 52))
		end
	end
	local function show(kind: string, heading: string, list: { Item }, onBack: (() -> ())?, keep: boolean?)
		for _, b in buttons do
			b:Destroy()
		end
		table.clear(buttons)
		api.kind, items, back = kind, list, onBack
		focus = if keep then math.clamp(focus, 1, math.max(1, #list)) else 1
		title.Text = heading
		for i, item in list do
			local b = Instance.new("TextButton")
			b.LayoutOrder = i
			b.Size = UDim2.new(1, -10, 0, 48)
			b.TextColor3 = Color3.new(1, 1, 1)
			b.Font = Enum.Font.GothamMedium
			b.TextSize = 16
			b.TextWrapped = true
			b.Selectable = false
			b.ZIndex = 22
			b.Activated:Connect(item.fn)
			b.Parent = scroll
			buttons[i] = b
		end
		paint()
		frame.Visible = true
	end
	local function cmd(c: any): () -> ()
		return function()
			title.Text = "Please wait..."
			send(c)
		end
	end
	local function confirm(question: string, yes: string, c: any, onBack: () -> ())
		-- Cancel comes first so it has focus.
		show(
			"confirm",
			question,
			{ { label = "Cancel", fn = onBack }, { label = yes, fn = cmd(c), danger = true } },
			onBack
		)
	end

	function api.isOpen(): boolean
		return frame.Visible
	end
	function api.close()
		frame.Visible = false
		api.kind = nil
	end
	function api.move(d: number)
		if #items == 0 then
			return
		end
		focus = (focus - 1 + d) % #items + 1
		paint()
		scroll.CanvasPosition = Vector2.new(0, math.max(0, (focus - 2) * 56))
	end
	function api.confirm()
		if items[focus] then
			items[focus].fn()
		end
	end
	function api.back()
		if back then
			back()
		end
	end

	function api.showSlots(e: any)
		local function again()
			api.showSlots(e)
		end
		local list: { Item } = {}
		if not e.ok then
			table.insert(list, { label = "Try again", fn = cmd({ type = "ListSlots" }) })
		end
		if e.restore then
			local r = e.restore
			table.insert(list, {
				label = "Restore backup of " .. r.name,
				fn = function()
					confirm(
						"Replace the damaged save of " .. r.name .. " with its backup?",
						"Restore",
						{ type = "RestoreWorld", slot = r.slot, confirm = r.id },
						again
					)
				end,
			})
		end
		local last = e.last and e.slots[e.last]
		if last and last.id then
			table.insert(
				list,
				{ label = "Continue: " .. last.name, fn = cmd({ type = "OpenWorld", slot = last.slot }) }
			)
		end
		for _, s in e.slots do
			if s.id then
				table.insert(list, {
					label = string.format("Slot %d: %s", s.slot, s.name),
					fn = function()
						local when = os.date("%b %d %H:%M", s.saved or 0)
						show("slot", string.format("%s (saved %s)", s.name, tostring(when)), {
							{ label = "Play", fn = cmd({ type = "OpenWorld", slot = s.slot }) },
							{
								label = "Replace with a new world",
								danger = true,
								fn = function()
									confirm(
										"Replace " .. s.name .. "? It will be gone for good.",
										"Replace " .. s.name,
										{ type = "CreateWorld", slot = s.slot, replace = s.id },
										again
									)
								end,
							},
							{
								label = "Delete",
								danger = true,
								fn = function()
									confirm(
										"Delete " .. s.name .. "? This cannot be undone.",
										"Delete " .. s.name,
										{ type = "DeleteWorld", slot = s.slot, confirm = s.id },
										again
									)
								end,
							},
							{ label = "Back", fn = again },
						}, again)
					end,
				})
			else
				table.insert(list, {
					label = string.format("Slot %d: New world", s.slot),
					fn = cmd({ type = "CreateWorld", slot = s.slot }),
				})
			end
		end
		local heading = e.message or "Worlds"
		if e.temporary then
			heading ..= " (Studio: saves are temporary)"
		end
		show("slots", heading, list, nil)
	end

	local goods: any = nil
	local function showGoods(keep: boolean?)
		if not goods then
			return
		end
		local list: { Item } = {}
		table.insert(list, { label = "Close", fn = api.close })
		table.insert(list, {
			label = "Save now",
			fn = function()
				send({ type = "SaveNow" })
			end,
		})
		table.insert(list, { label = "Save and quit", fn = cmd({ type = "SaveQuit" }) })
		table.insert(list, {
			label = "Test: add wood + mana-dense wood",
			fn = function()
				send({ type = "TestGrant" })
			end,
		})
		for i, m in goods.members do
			local to = goods.members[i % #goods.members + 1]
			for _, it in m.items do
				table.insert(list, {
					label = string.format("%s: %s x%d  (give 1 to %s)", m.name, it.name, it.qty, to.name),
					fn = function()
						send({ type = "GiveItem", from = m.id, to = to.id, index = it.index, qty = 1 })
					end,
				})
			end
		end
		local m = goods.members[1]
		show(
			"goods",
			string.format(
				"%s: %d tallies, %.1f/%d weight (%s)",
				m.name,
				m.tallies,
				m.weight,
				m.capacity,
				m.load
			),
			list,
			api.close,
			keep
		)
	end
	function api.setGoods(e: any)
		goods = e
		if api.kind == "goods" then
			showGoods(true)
		end
	end
	function api.openGoods()
		showGoods(false)
	end
	-- Game menu (D63). World rules, Settings and Field Guide arrive with the S5 menus.
	function api.failed(reason: string)
		if frame.Visible and title.Text == "Please wait..." then
			title.Text = reason
		end
	end

	function api.openGameMenu()
		local list: { Item } = {
			{ label = "Close", fn = api.close },
			{
				label = "Pack / Save",
				fn = function()
					showGoods(false)
				end,
			},
			{ label = "Save and quit", fn = cmd({ type = "SaveQuit" }) },
		}
		if api.extra then
			for _, item in api.extra() do
				table.insert(list, math.max(1, #list), item)
			end
		end
		show("game", "Game menu (World rules, Settings and Field Guide come later)", list, api.close)
	end
	return api
end

return slotsUi
