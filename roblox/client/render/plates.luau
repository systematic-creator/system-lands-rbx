--!strict
-- Overhead labels drawn in a ScreenGui under the HUD (playtest fixes, 12/29).
-- BillboardGuis with AlwaysOnTop drew over the HUD panels, so foe nameplates and health
-- bars piled up on the area label and on each other. These labels sit behind the HUD,
-- and overlapping ones are stacked upward by core.declutter. Defeated foes fade out.

local GuiService = game:GetService("GuiService")
local declutter = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared").core.declutter)

local plates = {}

local FADE_AFTER = 3 -- seconds a defeated label stays fully visible
local FADE_TIME = 1.5
local FAR = 140 -- studs; farther labels are hidden

type Plate = {
	root: Frame,
	top: TextLabel,
	name: TextLabel,
	back: Frame,
	fill: Frame,
	used: boolean,
}

function plates.new(gui: ScreenGui): any
	local layer = Instance.new("Frame")
	layer.Name = "OverheadLabels"
	layer.BackgroundTransparency = 1
	layer.Size = UDim2.fromScale(1, 1)
	layer.ZIndex = 0
	layer.Parent = gui
	return { layer = layer, pool = {} :: { Plate }, defeatedAt = {} :: { [string]: number } }
end

local function makePlate(p: any): Plate
	local root = Instance.new("Frame")
	root.AnchorPoint = Vector2.new(0.5, 1)
	root.Size = UDim2.fromOffset(230, 48)
	root.BackgroundTransparency = 1
	root.ZIndex = 0
	root.Visible = false
	root.Parent = p.layer
	local function text(y: number, h: number): TextLabel
		local l = Instance.new("TextLabel")
		l.Position = UDim2.fromOffset(0, y)
		l.Size = UDim2.new(1, 0, 0, h)
		l.BackgroundTransparency = 1
		l.TextColor3 = Color3.new(1, 1, 1)
		l.TextStrokeTransparency = 0.1
		l.Font = Enum.Font.GothamBold
		l.TextSize = 16
		l.ZIndex = 0
		l.Parent = root
		return l
	end
	local back = Instance.new("Frame")
	back.AnchorPoint = Vector2.new(0.5, 0)
	back.Position = UDim2.new(0.5, 0, 0, 38)
	back.Size = UDim2.fromOffset(90, 8)
	back.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
	back.BorderSizePixel = 0
	back.ZIndex = 0
	back.Parent = root
	local fill = Instance.new("Frame")
	fill.BorderSizePixel = 0
	fill.Size = UDim2.fromScale(1, 1)
	fill.ZIndex = 0
	fill.Parent = back
	local plate =
		{ root = root, top = text(0, 18), name = text(18, 18), back = back, fill = fill, used = false }
	table.insert(p.pool, plate)
	return plate
end

local function take(p: any): Plate
	for _, plate in p.pool do
		if not plate.used then
			plate.used = true
			return plate
		end
	end
	local plate = makePlate(p)
	plate.used = true
	return plate
end

local function alpha(plate: Plate, a: number)
	plate.top.TextTransparency = a
	plate.name.TextTransparency = a
	plate.top.TextStrokeTransparency = 0.1 + 0.9 * a
	plate.name.TextStrokeTransparency = 0.1 + 0.9 * a
	plate.back.BackgroundTransparency = a
	plate.fill.BackgroundTransparency = a
end

-- Gathers labels, projects them, stacks overlaps and draws them. Call once per frame.
function plates.step(p: any, fightView: any, views: any, hidden: string?, dt: number)
	for _, plate in p.pool do
		plate.used = false
		plate.root.Visible = false
	end
	local cam = workspace.CurrentCamera
	if not cam then
		return
	end
	local inset = GuiService:GetGuiInset()
	local items: { any } = {}
	local seenDefeated: { [string]: boolean } = {}

	for id, v in views.views do
		if id ~= hidden and v.label.Text ~= "" then
			local adornee = v.model.PrimaryPart
			local ally = fightView.allies[id]
			local allyOn = ally ~= nil and ally.want == true
			if ally and ally.gui.Enabled then
				ally.gui.Enabled = false
			end
			if v.bb and v.bb.Enabled then
				v.bb.Enabled = false
			end
			local at = if adornee
				then adornee.Position + Vector3.new(0, if v.down then 3.6 - v.lift else v.plateY, 0)
				else nil
			if at then
				table.insert(items, {
					id = "m:" .. id,
					at = at,
					name = v.label.Text,
					top = if allyOn then ally.top.Text else "",
					bar = if allyOn then ally.frac else nil,
					ally = allyOn,
					rank = 3,
					fade = 0,
				})
			end
		end
	end

	for id, r in fightView.foes do
		local f = r.data
		local b = r.bar
		if b.gui.Enabled then
			b.gui.Enabled = false
		end
		local named = b.name ~= nil
		if not named then
			continue
		end
		local defeated = f.state ~= "up"
		local fade = 0
		if defeated then
			seenDefeated[id] = true
			local since = p.defeatedAt[id]
			if not since then
				since = 0
				p.defeatedAt[id] = 0
			end
			p.defeatedAt[id] = since + dt
			fade = math.clamp((p.defeatedAt[id] - FADE_AFTER) / FADE_TIME, 0, 1)
			if fade >= 1 then
				continue
			end
		else
			p.defeatedAt[id] = nil
		end
		local body = r.model.PrimaryPart
		if body then
			table.insert(items, {
				id = "f:" .. id,
				at = body.Position + Vector3.new(
					0,
					if r.rig
						then (if defeated and not f.carried then 3 - r.y else r.plateY)
						else (b.gui.StudsOffsetWorldSpace.Y - body.Size.Y / 2) + 1.2,
					0
				),
				name = b.name.Text,
				top = b.top.Text,
				bar = if b.back.Visible then f.hp / math.max(f.max, 1) else nil,
				rank = if defeated then 1 else 2,
				fade = fade,
			})
		end
	end
	for id in p.defeatedAt do
		if not seenDefeated[id] then
			p.defeatedAt[id] = nil
		end
	end

	local boxes = {}
	local shown = {}
	for _, it in items do
		local sp, onScreen = cam:WorldToViewportPoint(it.at)
		if onScreen and sp.Z < FAR then
			local w = math.max(90, math.min(230, #it.name * 9 + 16))
			it.sx, it.sy = sp.X - inset.X, sp.Y - inset.Y
			it.w = w
			table.insert(boxes, { id = it.id, x = sp.X, y = sp.Y - 24, w = w, h = 48, rank = it.rank })
			table.insert(shown, it)
		end
	end
	local shift = declutter.stack(boxes, 2)
	for _, it in shown do
		local plate = take(p)
		plate.root.Visible = true
		plate.root.Size = UDim2.fromOffset(it.w, 48)
		plate.root.Position = UDim2.fromOffset(it.sx, it.sy + (shift[it.id] or 0))
		plate.name.Text = it.name
		plate.top.Text = it.top
		plate.name.TextColor3 = if it.rank == 1 then Color3.fromRGB(200, 200, 200) else Color3.new(1, 1, 1)
		plate.back.Visible = it.bar ~= nil
		if it.bar then
			plate.fill.Size = UDim2.fromScale(math.clamp(it.bar, 0, 1), 1)
			plate.fill.BackgroundColor3 = if it.ally
				then Color3.fromRGB(90, 210, 110)
				else Color3.fromRGB(230, 80, 70)
		end
		alpha(plate, it.fade)
	end
end

return plates
