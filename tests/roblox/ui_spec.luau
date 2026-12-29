--!strict
local t = require("../shared/harness")
local nav = require("../../roblox/client/ui/nav")
local theme = require("../../roblox/client/ui/theme")
local chips = require("../../roblox/client/ui/tagchips")
local status = require("../../roblox/client/ui/status")
local inspect = require("../../roblox/client/ui/inspect")
local inventory = require("../../roblox/client/ui/inventory")
local transfer = require("../../roblox/client/ui/transfer")
local paths = require("../../roblox/client/ui/paths")
local dialogue = require("../../roblox/client/ui/dialogue")
local map = require("../../roblox/client/ui/map")
local partybar = require("../../roblox/client/ui/partybar")
local strip = require("../../roblox/client/ui/orderstrip")
local stealth = require("../../roblox/client/ui/stealth")
local bindings = require("../../roblox/client/input/bindings")
local tagview = require("../../shared/core/tagview")
local proto = require("../../shared/data/proto_ui")
local sheets = require("../../shared/api/sheets")

local function ctx(): any
	local c: any = { nav = nav.new(), sheets = {}, filters = {}, tags = tagview, sent = {}, dev = true }
	c.tag = function()
		return { family = "Fam", desc = "Desc" }
	end
	c.send = function(x)
		table.insert(c.sent, x)
	end
	c.request = function(kind, id)
		table.insert(c.sent, { kind = kind, id = id })
	end
	c.memberSwitch = function() end
	return c
end
local function press(rows: { any }, text: string)
	for _, r in rows do
		if r.act and string.find(r.text, text, 1, true) then
			r.act()
			return
		end
	end
	error("no row " .. text)
end
local function entry(): any
	return { kind = "system", build = function() end, focus = 1, tab = 1, state = {} }
end

t.test("navigation", function()
	local n = nav.new()
	local e = nav.push(n, "a", function()
		return { title = "A", rows = {} }
	end)
	nav.move(e, 3, -1)
	t.eq(e.focus, 3)
	nav.switch(e, 4, -1)
	t.eq(e.tab, 4)
	t.eq(e.focus, 1)
	nav.drop(n, "a")
	t.ok(not nav.isOpen(n))
end)

t.test("theme contrast", function()
	local c = theme.colors
	for _, bg in { "panel", "row", "focus", "danger" } do
		t.ok(theme.contrast(c.text, c[bg]) >= 4.5, bg)
	end
	t.ok(theme.contrast(c.muted, c.panel) >= 4.5)
	t.ok(theme.contrast(c.accent, c.panel) >= 4.5)
	t.ok(theme.TEXT * theme.scale(true, 1080) >= 26)
end)

t.test("chips", function()
	t.eq(chips.compact({ "rarity.common", "use.food" }), "[Food]")
	local c = ctx()
	local rows = {}
	chips.add(rows, c, { "use.food" }, true)
	press(rows, "Unknown")
	t.eq((nav.top(c.nav) :: any).build().rows[1].text, chips.UNKNOWN_HINT)
end)

t.test("every screen builds", function()
	local c = ctx()
	local e = entry()
	local rows: any = {}
	status.rows(rows, c, e)
	inventory.rows(rows, c, e)
	paths.rows(rows, c)
	paths.journal(rows, c, e)
	map.rows(rows, c)
	t.eq(#rows, 5)
	local stats = { { name = "Perception", value = 5 } }
	c.sheets.status = {
		name = "A",
		hp = 5,
		max = 10,
		fatigue = 0,
		armor = 0,
		stance = "Hold",
		tallies = 3,
		stats = stats,
		growth = proto.growth,
		sample = true,
	}
	rows = {}
	status.rows(rows, c, e)
	press(rows, "Show growth")
	status.rows({}, c, e)
	c.sheets.paths = { slots = 4, paths = proto.paths, sample = true }
	rows = {}
	paths.rows(rows, c)
	for _, p in proto.paths do
		t.ok(#paths.detail(c, proto.paths, p).rows > 2)
	end
	press(rows, "Filter")
	local top: any = nav.top(c.nav)
	press(top.build().rows, "[ ]")
	press(top.build().rows, "Clear filters")
	nav.close(c.nav)
	c.sheets.journal =
		{ quests = proto.quests, people = { { id = "x", name = "X", job = "J", level = "Met", tags = {} } } }
	paths.journal({}, c, e)
	e.state.people = true
	paths.journal({}, c, e)
	c.sheets.map = {
		width = 4,
		height = 4,
		cx = 0,
		cz = 0,
		cells = { { cx = 0, cz = 0, state = 3, name = "Wood", tags = { "biome.x" } } },
	}
	t.eq(#map.rows({}, c).cells, 1)
	for _, lv in sheets.LEVELS do
		for tab = 1, 5 do
			local s: any = {
				kind = "person",
				name = "N",
				level = lv,
				job = "J",
				gear = "G",
				condition = "Healthy",
				paths = {},
				tags = {},
			}
			if lv == "Trusted" then
				s = table.clone(proto.people[1])
				s.kind, s.level, s.condition, s.stats = "person", lv, "Healthy", stats
			end
			t.ok(#inspect.screen(c, s, tab).rows > 0, lv .. tab)
		end
	end
	inspect.screen(c, {
		kind = "creature",
		name = "D",
		role = "Prey",
		state = "Calm",
		condition = "Hurt",
		behavior = "B",
		perception = "Keen",
		per = 9,
	}, 1)
	inspect.screen(c, { kind = "thing", name = "T", left = 2 }, 1)
	press(inspect.picker(c, { { id = "q", name = "Q", d = 3 } }).rows, "Q")
	t.eq(c.sent[#c.sent].id, "q")
	c.sheets.dialogue = { id = "d", name = "D", text = "Hi", options = { "Yes" }, level = "Met" }
	press(dialogue.screen(c).rows, "Yes")
	t.eq(c.sent[#c.sent].choice, 1)
end)

t.test("transfer and trade", function()
	local c = ctx()
	local item = {
		index = 2,
		name = "Wood",
		qty = 8,
		weight = 1,
		value = 2,
		unit = 2,
		price = 3,
		tags = { "mat.wood" },
	}
	local a =
		{ id = "a", name = "A", weight = 8, capacity = 40, load = "Light", tallies = 0, items = { item } }
	local b = { id = "b", name = "B", weight = 0, capacity = 40, load = "Light", tallies = 0, items = {} }
	c.goods = { members = { a, b } }
	local rows = {}
	inventory.rows(rows, c, entry())
	press(rows, "Wood")
	press((nav.top(c.nav) :: any).build().rows, "Give 5 to B")
	t.eq(c.sent[1].qty, 5)
	t.ok(not nav.isOpen(c.nav))
	c.sheets.trade = { name = "T", cash = 9, tallies = 9, buy = { item }, sell = {} }
	press(transfer.trade(c, 1).rows, "Wood")
	press((nav.top(c.nav) :: any).build().rows, "Buy 1")
	t.eq(c.sent[2].side, "buy")
	transfer.trade(c, 2)
	for u = 1, 9 do
		t.eq(transfer.price("buy", u, 7), sheets.buyPrice(u, 7))
		t.eq(transfer.price("sell", u, 7), sheets.sellPrice(u, 7))
	end
	t.listEq(transfer.amounts(80), { 1, 5, 50 })
end)

t.test("hud text and cones", function()
	local m = { id = "m", name = "A", orders = { { kind = "Move" } } }
	local label, frac = partybar.entry(m, { hp = 5, max = 10, state = "up" }, true, true)
	t.ok(string.find(label, "sneak", 1, true))
	t.eq(frac, 0.5)
	t.ok(strip.text({ members = { m }, speed = 0 }, "m", "top"))
	t.eq(strip.text({ members = { m }, speed = 0 }, "m", "third"), nil)
	t.eq(stealth.limit("top", false, false, "Automatic"), 4)
	t.eq(stealth.limit("top", true, false, "Automatic"), 6)
	t.eq(stealth.limit("third", false, true, "Automatic"), 2)
	t.eq(stealth.limit("first", false, true, "Automatic"), 1)
	t.eq(stealth.limit("third", false, false, "Automatic"), 0)
	t.eq(stealth.limit("top", false, true, "Off"), 0)
	local list = { { id = "a" }, { id = "b" }, { id = "c" } }
	t.eq(stealth.pick(list, 2, "c", "Automatic")[1].id, "c")
	t.eq(#stealth.pick(list, 1, nil, "Selected"), 0)
	local seen = {}
	for _, s in stealth.STATES do
		t.ok(not seen[s.icon])
		seen[s.icon] = true
	end
	t.eq(bindings.action("direct", "ButtonY"), "inspect")
	t.eq(bindings.action("top", "ButtonR3"), "sneak")
end)

t.test("companion behavior screen", function()
	local behavior = require("../../roblox/client/ui/behavior")
	local d = require("../../shared/data/autonomy")
	local commands = require("../../shared/api/commands")
	local c, e = ctx(), entry()
	c.sheets.behavior = {
		id = "m2",
		name = "B",
		preset = "Support",
		rules = { "focus" },
		work = { cook = 2 },
		day = d.schedules[1].day,
		on = false,
		live = false,
	}
	local rows = behavior.screen(c, e, d).rows
	press(rows, "[ ] Cautious")
	press(rows, "Rule 2: None")
	press((nav.top(c.nav) :: any).build().rows, "weakest")
	t.ok(not nav.isOpen(c.nav))
	e.tab = 2
	rows = behavior.screen(c, e, d).rows
	press(rows, "Settlement work: Off")
	press(rows, "Cook: 2")
	press(rows, "08:00-12:00  Work")
	press(rows, "Night watch")
	t.eq(#c.sent, 6)
	for _, cmd in c.sent do
		t.ok(commands.validate(cmd))
	end
end)

t.test("field guide", function()
	local guide = require("../../roblox/client/ui/guide")
	local c = ctx()
	c.sheets.guide =
		{ live = true, on = true, auto = false, entries = { { title = "A", text = "B", learned = true } } }
	local rows = {}
	guide.rows(rows, c)
	press(rows, "Guidance: On")
	press(rows, "starts: Off")
	t.eq(c.sent[1].op, "skip")
	t.eq(c.sent[2].op, "accept")
	t.ok(string.find(rows[2].text, "tips only", 1, true))
	t.eq(rows[4].text, "A (learned)")
	t.eq(#guide.orders({ offer = "autopause" }), 3)
	t.eq(guide.orders({ guide = true, tip = "x" })[1].arg, "skip")
	t.eq(#guide.orders(nil), 0)
	t.eq(guide.tip({ tip = "x", pad = "y" }, true), "y")
	t.ok(string.find(guide.tip({ offer = "autopause" }, false) :: string, "Orders", 1, true))
end)

t.finish("ui_spec")
