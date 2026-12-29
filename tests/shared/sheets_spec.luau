--!strict
local t = require("./harness")
local f = require("./fixture")
local play = require("../../shared/api/play")
local overworld = require("../../shared/api/overworld")
local combat = require("../../shared/api/combat")
local goods = require("../../shared/api/goods")
local sheets = require("../../shared/api/sheets")
local commands = require("../../shared/api/commands")
local tagview = require("../../shared/core/tagview")
local proto = require("../../shared/data/proto_ui")
local serialize = require("../../shared/save/serialize")
local schema = require("../../shared/schema/save")
local ledger = require("../../shared/sim/ledger")
local clock = require("../../shared/sim/time")

local function cmd(st: any, c: any): (boolean, any, { any })
	local ok, why = commands.validate(c)
	assert(ok, why)
	local out = {}
	local done, err = st.commands[c.type](c, out)
	return done, err, out
end
local function sheet(st: any, kind: string, id: string?): any
	local ok, err, out = cmd(st, { type = "RequestSheet", kind = kind, id = id })
	assert(ok, tostring(err))
	return out[1].body
end
local function setup(): (any, any)
	local st = overworld.new(play, 42)
	overworld.populate(st)
	serialize.attach(st, f.W1, 42)
	goods.install(st)
	overworld.install(st)
	combat.install(st, overworld.start())
	return st, sheets.install(st, overworld.start())
end
local function goTo(st: any, rec: any)
	local m = st.party.members[1]
	st.party.controlled = m.id
	m.mover.x, m.mover.z = rec.x, rec.z
end

t.test("tag filters widen within a family and narrow across families", function()
	local list = {
		{ tags = { "role.combat", "form.bow" } },
		{ tags = { "role.noncombat" } },
		{ tags = { "role.combat", "form.melee" } },
	}
	t.eq(#tagview.filter(list, {}), 3)
	t.eq(#tagview.filter(list, { ["form.bow"] = true, ["form.melee"] = true }), 2)
	t.eq(#tagview.filter(list, { ["role.combat"] = true, ["form.bow"] = true }), 1)
	t.ok(#tagview.chips(proto.paths, { "disc", "role", "form" }) <= 8)
	t.listEq(tagview.shared({ "a.b", "a.c" }, { "a.c" }), { "a.c" })
end)

t.test("sample content uses registered tags and items", function()
	for _, group in { proto.paths, proto.quests, proto.people } do
		for _, e in group do
			for _, id in e.tags do
				t.ok(f.index.byId[id], id)
			end
			for _, id in e.score or {} do
				t.ok(f.index.byId[id], id)
			end
		end
	end
	for _, p in proto.people do
		for _, node in p.talk do
			for _, o in node.options do
				t.ok(o.next == nil or p.talk[o.next] ~= nil, o.label)
			end
		end
	end
end)

t.test("sheets describe the world", function()
	local st = setup()
	t.eq(#sheet(st, "status").stats, 12)
	t.ok(#sheet(st, "paths").paths > 0)
	t.ok(#sheet(st, "journal").quests > 0)
	t.ok(#sheet(st, "map").cells > 0)
	t.ok(#sheet(st, "rules").rules > 0)
	t.ok(#sheet(st, "guide").entries > 0)
	t.ok((cmd(st, { type = "TestFight", kind = "cutters" })))
	for _, e in sheet(st, "nearby").list do
		t.ok(sheet(st, "inspect", e.id).name)
	end
	for _, foe in st.extra.combat.list do
		if foe.side ~= "party" then
			goTo(st, foe.mover)
			t.ok(sheet(st, "inspect", foe.id).condition)
		end
	end
	t.ok(not (cmd(st, { type = "RequestSheet", kind = "nope" })))
	t.ok(not (cmd(st, { type = "RequestSheet", kind = "inspect", id = "99999_99999/x" })))
	t.ok(not (cmd(st, { type = "RequestSheet", kind = "inspect", id = "junk/x" })))
end)

t.test("talking reveals more about a person", function()
	local st, ui = setup()
	local id = "npc.tavi_orrel"
	t.eq(sheet(st, "inspect", id).level, "Seen")
	t.ok(not (cmd(st, { type = "Talk", id = id, choice = 0 })), "too far")
	goTo(st, ui.people[id])
	local ok, _, out = cmd(st, { type = "Interact" })
	t.ok(ok)
	t.eq(out[1].kind, "dialogue")
	t.eq(sheet(st, "inspect", id).level, "Met")
	t.eq(sheet(st, "inspect", id).stats, nil)
	cmd(st, { type = "Talk", id = id, choice = 2 })
	cmd(st, { type = "Talk", id = id, choice = 1 })
	cmd(st, { type = "Talk", id = id, choice = 1 })
	cmd(st, { type = "Talk", id = id, choice = 1 })
	local s = sheet(st, "inspect", id)
	t.eq(s.level, "Trusted")
	t.eq(#s.stats, 12)
	t.ok(not (cmd(st, { type = "Talk", id = id, choice = 1 })), "ended")
end)

t.test("sample trade keeps the books balanced", function()
	local st, ui = setup()
	local rec = ui.merchant
	goTo(st, rec)
	local h = clock.calendar(st.clock.elapsed).hour
	t.ok(h >= 6 and h < 20, "starts in trading hours: " .. h)
	local w = st.extra.world
	local inv = w.inventories[st.party.members[1].id]
	ledger.create(w.ledger, inv, 100, "test")
	local before = inv.tallies
	cmd(st, { type = "Talk", id = rec.def.id, choice = 0 })
	local ok, _, out = cmd(st, { type = "Talk", id = rec.def.id, choice = 1 })
	t.ok(ok)
	t.eq(out[2].kind, "trade")
	local row = out[2].body.buy[1]
	t.ok((cmd(st, { type = "Trade", side = "buy", index = 1, qty = 5 })))
	t.eq(inv.tallies, before - sheets.buyPrice(row.unit, 5))
	local idx = 0
	for i, s in sheet(st, "trade").sell do
		if s.name == row.name then
			idx = i
		end
	end
	t.ok((cmd(st, { type = "Trade", side = "sell", index = idx, qty = 5 })))
	t.ok(not (cmd(st, { type = "Trade", side = "steal", index = 1, qty = 1 })))
	t.ok(not (cmd(st, { type = "Trade", side = "buy", index = 400, qty = 1 })))
	t.ok(ledger.balanced(w.ledger, w.inventories))
	t.ok((schema.validate(serialize.write(st), f.index)))
end)

t.test("followers copy sneaking and sprinting ends it", function()
	local st = setup()
	local a, b = st.party.members[1], st.party.members[2]
	st.party.controlled = a.id
	cmd(st, { type = "SetSneak", member = a.id, on = true })
	t.ok(a.mover.sneaking and b.mover.sneaking)
	t.ok(play.snapshot(st).stealth.sneaking[a.id])
	cmd(st, { type = "Steer", dx = 1, dz = 0, sprint = true })
	t.ok(not a.mover.sneaking and not b.mover.sneaking)
	cmd(st, { type = "SetSneak", member = b.id, on = true })
	cmd(st, { type = "SetSneak", member = a.id, on = false })
	t.ok(b.mover.sneaking, "own order kept")
	t.ok(not (cmd(st, { type = "SetSneak", member = "zz", on = true })))
end)

t.test("cones stop at walls", function()
	local open = sheets.coneRays(function()
		return false
	end, 0.5, 0.5, 1, 0, 8)
	t.eq(#open, 12)
	t.eq(open[6], 8)
	local walled = sheets.coneRays(function(x)
		return x >= 3
	end, 0.5, 0.5, 1, 0, 8)
	t.ok(walled[6] <= 3)
	local st = setup()
	cmd(st, { type = "TestFight", kind = "lone" })
	for _ = 1, 8 do
		play.step(st, 0.1, {})
	end
	t.ok(#play.snapshot(st).stealth.cones > 0)
end)

t.finish("sheets_spec")
