--!strict
-- S5 wiring (B044): connects the System menu, inspect, dialogue, trade and stealth view.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local tagview = require(Shared.core.tagview)
local registry = require(Shared.data.tags)
local tune = require(Shared.core.tune)
local tuning = require(Shared.data.tuning)

local ui = script.Parent.ui
local nav = require(ui.nav)
local widgets = require(ui.widgets)
local status = require(ui.status)
local inspect = require(ui.inspect)
local inventory = require(ui.inventory)
local transfer = require(ui.transfer)
local paths = require(ui.paths)
local dialogue = require(ui.dialogue)
local map = require(ui.map)
local stealth = require(ui.stealth)
local ambush = require(ui.ambush)
local behavior = require(ui.behavior)
local guide = require(ui.guide)
local autonomyData = require(Shared.data.autonomy)
local creation = require(ui.creation)
local creationLib = {
	creation = require(Shared.system.creation),
	stats = require(Shared.system.stats),
	data = require(Shared.data.stats),
}
local cones = require(script.Parent.render.cones)

local wiring = {}

local TABS = { "Status", "Pack", "Paths", "Journal", "Map", "Messages" }
local KIND: { [number]: string } = { "status", "", "paths", "journal", "map" }

local info: { [string]: any }? = nil
local function tag(id: string): any
	if not info then
		local fams, out = {}, {}
		for _, f in registry.families do
			fams[f.id] = f.label
		end
		for _, t in registry.tags do
			out[t.id] = { family = fams[t.family] or t.family, desc = t.definition }
		end
		info = out
	end
	return (info :: any)[id]
end

-- deps: send, snap(), focus(), guard(name, fn), pad()
function wiring.new(gui: ScreenGui, big: boolean, deps: any): any
	local api: any = {}
	local view = cones.new(big)
	local n = nav.new()
	local log: { string } = {}
	local ctx: any = {
		nav = n,
		sheets = {},
		filters = {},
		tags = tagview,
		tag = tag,
		send = deps.send,
		dev = tune.boolean(tuning, "test_build"),
	}
	local who: string? = nil
	local asked: string? = nil
	local askedAt = 0
	local wantInspect = false
	local wantPick = false
	local wantBehavior = false
	local setup: any = nil -- the new-world flow while it is open
	local rand = Random.new()

	ctx.request = function(kind: string, id: string?)
		if kind == "inspect" then
			wantInspect = true
			view.selected = id
		elseif kind == "nearby" then
			wantPick = true
		end
		deps.send({ type = "RequestSheet", kind = kind, id = id })
	end

	local function members(): { any }
		local s = deps.snap()
		return if s then s.members else {}
	end
	local function cycle(kind: string, id: string?, d: number)
		local list = members()
		for i, m in list do
			if m.id == id then
				who = list[(i - 1 + d) % #list + 1].id
				ctx.request(kind, who)
				return
			end
		end
	end
	ctx.memberSwitch = function(rows: { nav.Row }, kind: string, s: any)
		if #members() > 1 then
			nav.button(rows, s.name .. " (switch)", function()
				cycle(kind, s.id, 1)
			end)
		else
			nav.text(rows, s.name, "head")
		end
	end

	local function paused(): boolean
		local s = deps.snap()
		return s ~= nil and s.speed == 0
	end
	local w = widgets.new(gui, n, big, function()
		local e = nav.top(n)
		if e and e.kind == "system" then
			return { { text = if paused() then "Resume" else "Pause to read", act = api.pause } }
		end
		return {}
	end)
	n.changed = function()
		if setup and deps.pad then
			w.pad = deps.pad()
		end
		if not deps.guard("menu", w.render) then
			table.clear(n.stack)
			deps.guard("menu", w.render)
		end
		if setup and not nav.isOpen(n) then
			local leave = setup.leave
			setup = nil
			leave()
		end
	end

	-- World settings, then character creation. leave() runs if the player backs out.
	function api.create(slot: number, replace: string?, leave: () -> ())
		table.clear(n.stack)
		setup = {
			nav = n,
			send = deps.send,
			flash = w.flash,
			leave = leave,
			roll = function(max: number)
				return rand:NextInteger(1, max)
			end,
			pad = function()
				return w.pad
			end,
		}
		creation.open(setup, creationLib, slot, replace)
	end

	function api.pause()
		if setup then
			local e = nav.top(n)
			if e and e.kind == "create" then
				setup.start()
			end
			return
		end
		deps.send({ type = "TogglePause" })
	end
	function api.isOpen(): boolean
		return nav.isOpen(n)
	end
	function api.close()
		nav.close(n)
	end
	function api.back()
		nav.pop(n)
	end
	api.move, api.confirm, api.tab = w.move, w.confirm, w.tab
	if deps.pad then
		local move = w.move
		api.move = function(d: number)
			if setup and not w.pad and deps.pad() then
				n.changed()
				return
			end
			move(d)
		end
	end
	-- D-pad left and right change a value during creation and switch tabs elsewhere.
	function api.side(d: number)
		if not (setup and w.step(d)) then
			w.tab(d)
		end
	end
	function api.member(d: number)
		local e = nav.top(n)
		if e and e.kind == "behavior" and ctx.sheets.behavior then
			cycle("behavior", ctx.sheets.behavior.id, d)
			return
		end
		if not e or e.kind ~= "system" then
			return
		end
		local kind = KIND[e.tab]
		if kind == "status" or kind == "paths" then
			cycle(kind, who, d)
		elseif e.tab == 2 then
			local count = math.max(1, #members())
			e.state.who = ((e.state.who or 1) - 1 + d) % count + 1
			n.changed()
		end
	end

	local function system(e: nav.Entry): nav.Screen
		local rows: { nav.Row } = {}
		local grid = nil
		local kind = KIND[e.tab]
		if kind and kind ~= "" and asked ~= kind then
			asked, askedAt = kind, os.clock()
			ctx.request(kind, if kind == "status" or kind == "paths" then who else nil)
		end
		if e.tab == 1 then
			status.rows(rows, ctx, e)
		elseif e.tab == 2 then
			inventory.rows(rows, ctx, e)
		elseif e.tab == 3 then
			paths.rows(rows, ctx)
		elseif e.tab == 4 then
			paths.journal(rows, ctx, e)
		elseif e.tab == 5 then
			grid = map.rows(rows, ctx)
		elseif #log == 0 then
			nav.text(rows, "No messages yet.", "muted")
		else
			for i = #log, 1, -1 do
				nav.text(rows, log[i])
			end
		end
		return { title = "System", rows = rows, tabs = TABS, tab = e.tab, grid = grid }
	end

	function api.open(tab: number?)
		table.clear(n.stack)
		asked, who = nil, deps.focus()
		local state = { who = 1 }
		for i, m in members() do
			if m.id == who then
				state.who = i
			end
		end
		-- Build once the tab is set, so only the wanted sheet is asked for.
		local changed = n.changed
		n.changed = function() end
		local e = nav.push(n, "system", system, state)
		e.tab = tab or 1
		n.changed = changed
		n.changed()
	end

	function api.ambush()
		ctx.sheets.ambush = nil
		ctx.request("ambush")
	end
	function api.behavior(id: string?)
		wantBehavior = true
		ctx.request("behavior", id)
	end
	function api.inspect()
		ctx.request("nearby")
	end

	local function page(kind: string, title: string, fill: (rows: { nav.Row }) -> ())
		nav.push(n, kind, function()
			local rows: { nav.Row } = {}
			fill(rows)
			return { title = title, rows = rows }
		end)
	end
	function api.rules()
		ctx.sheets.rules = nil
		ctx.request("rules")
		page("rules", "World rules", function(rows)
			local s = ctx.sheets.rules
			if not s then
				nav.text(rows, "Loading...", "muted")
				return
			end
			nav.text(rows, "Preset: " .. tostring(s.preset), "head")
			for _, r in s.rules do
				nav.text(rows, r.name .. ": " .. r.value)
			end
			nav.text(rows, "Rules can't be changed in this version.", "muted")
		end)
	end
	function api.settings()
		page("settings", "Settings", function(rows)
			nav.button(rows, "Vision cones: " .. view.mode, function()
				local i = table.find(stealth.MODES, view.mode) or 1
				view.mode = stealth.MODES[i % #stealth.MODES + 1]
				n.changed()
			end)
			nav.text(
				rows,
				"Automatic shows nearby watchers. Selected shows only the one you last inspected. This never changes detection.",
				"muted"
			)
		end)
	end
	function api.guide()
		ctx.request("guide")
		page("guide", "Field Guide", function(rows)
			guide.rows(rows, ctx)
		end)
	end

	function api.log(text: string)
		if log[#log] ~= text then
			table.insert(log, text)
			if #log > 30 then
				table.remove(log, 1)
			end
		end
	end
	function api.failed(reason: string)
		wantInspect, wantPick, wantBehavior = false, false, false
		if setup then
			setup.retry()
		end
		if nav.isOpen(n) then
			w.flash(reason)
		end
	end
	function api.goods(e: any)
		ctx.goods = e
		local top = nav.top(n)
		if top and top.kind == "system" and top.tab == 2 then
			n.changed()
		end
	end
	function api.sheet(e: any)
		local kind, body = e.kind, e.body
		if type(kind) ~= "string" or type(body) ~= "table" then
			return
		end
		if kind == "inspect" then
			if wantInspect then
				wantInspect = false
				nav.push(n, "inspect", function(entry)
					return inspect.screen(ctx, body, entry.tab)
				end)
			end
			return
		elseif kind == "nearby" then
			if wantPick then
				wantPick = false
				nav.push(n, "pick", function()
					return inspect.picker(ctx, body.list)
				end)
			end
			return
		end
		if kind == "ambush" then
			if body.closed then
				nav.drop(n, "ambushTarget")
				nav.drop(n, "ambush")
			elseif not ctx.sheets.ambush then
				ctx.sheets.ambush = body
				nav.push(n, "ambush", function()
					return ambush.screen(ctx)
				end)
			else
				ctx.sheets.ambush = body
				if nav.isOpen(n) then
					n.changed()
				end
			end
			return
		end
		ctx.sheets[kind] = body
		if kind == "behavior" and wantBehavior then
			wantBehavior = false
			nav.push(n, "behavior", function(entry)
				return behavior.screen(ctx, entry, autonomyData)
			end)
			return
		end
		if kind == "dialogue" then
			if body.closed then
				nav.drop(n, "dialogue")
			else
				local d = nav.find(n, "dialogue")
				if d then
					d.focus = 1
					n.changed()
				else
					table.clear(n.stack)
					nav.push(n, "dialogue", function()
						return dialogue.screen(ctx)
					end)
				end
			end
		elseif kind == "trade" and not nav.find(n, "trade") then
			nav.push(n, "trade", function(entry)
				return transfer.trade(ctx, entry.tab)
			end)
		elseif nav.isOpen(n) then
			n.changed()
		end
	end

	local wasPaused = false
	function api.update(snap: any, camView: string, focus: string, pad: boolean)
		w.pad = pad
		cones.apply(view, snap, camView, snap.controlled or focus)
		local top = nav.top(n)
		local now = snap.speed == 0
		if top and top.kind == "system" then
			if now ~= wasPaused then
				n.changed()
			end
			-- Keep health and position current while reading.
			if
				(asked == "status" or asked == "map")
				and KIND[top.tab] == asked
				and not now
				and os.clock() - askedAt > 3
			then
				askedAt = os.clock()
				ctx.request(asked, if asked == "status" then who else nil)
			end
		end
		wasPaused = now
	end
	function api.reset()
		setup = nil
		table.clear(n.stack)
		table.clear(ctx.sheets)
		table.clear(ctx.filters)
		table.clear(log)
		ctx.goods, asked, view.selected = nil, nil, nil
		wantInspect, wantPick, wantBehavior = false, false, false
		cones.apply(view, {}, "third", "")
		n.changed()
	end
	return api
end

return wiring
