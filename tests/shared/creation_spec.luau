--!strict
local t = require("./harness")
local s = require("./story")
local f = require("./fixture")
local creation = require("../../shared/system/creation")
local stats = require("../../shared/system/stats")
local data = require("../../shared/data/stats")
local play = require("../../shared/api/play")
local opening = require("../../shared/api/opening")
local goods = require("../../shared/api/goods")
local commands = require("../../shared/api/commands")
local serialize = require("../../shared/save/serialize")
local rng = require("../../shared/core/rng")

local function world(draft: any, preset: string?): any
	local st = opening.new(play, 5)
	opening.populate(st)
	local w = serialize.attach(st, f.W1, 5)
	serialize.giveStartingKit(w, "m1")
	creation.applyPreset(w.base.header.settings, creation.preset(preset))
	creation.apply(st, draft)
	opening.setup(st)
	goods.install(st)
	return st
end

t.test("defaults are valid and keep every point", function()
	local d = creation.default()
	local cmd = creation.encode(d, 1, nil, "Standard")
	local ok, why = commands.validate(cmd)
	t.ok(ok, why)
	local back = creation.decode(cmd)
	t.eq(back.name, "Lost Wanderer")
	for _, p in creation.PICKS do
		t.ok(#p.options <= 9)
		t.eq(creation.option(p, {}).id, p.default)
		t.eq(back.look[p.id], p.default)
	end
	for _, name in creation.NAMES do
		t.eq(creation.cleanName(name), name)
	end
	local st = world(back)
	t.eq(serialize.write(st).characters.m1.usp, 10)
	t.eq(st.extra.sheets.providers.status().usp, 10)
end)

t.test("choices reach play and survive a reload", function()
	local d = creation.default()
	d.name = "Wren"
	d.look.hair, d.look.build, d.look.top = "hood", "tall", "red"
	d.alloc = stats.spread("Scout")
	d.alloc.DEX = 2
	local st = world(creation.decode(creation.encode(d, 2, nil, "Hardcore")), "Hardcore")
	for _, x in { st, (s.reload(st)) } do
		t.eq(x.party.members[1].name, "Wren")
		local a = x.extra.combat
		t.eq(a.byId.m1.stats.PERCEPTION, 7)
		t.eq(a.byId.m1.stats.AGILITY, 8)
		t.eq(a.taken, 1.25)
		t.eq(x.extra.world.base.header.settings.rules["rule.storyteller"], "Eventful")
		local snap = play.snapshot(x)
		t.eq(snap.looks.m1.hair, "hood")
		t.eq(snap.looks.m1.build, "tall")
		t.eq(serialize.write(x).characters.m1.usp, 1)
	end
end)

t.test("worlds without choices keep the plain figure", function()
	local st = s.new()
	t.eq(play.snapshot(st).looks, nil)
	local base = serialize.defaultSettings(5)
	creation.applyPreset(base, creation.preset(nil))
	for k, v in serialize.defaultSettings(5).rules do
		t.eq(base.rules[k], v, k)
	end
	t.eq(creation.preset("Nope"), nil)
end)

t.test("bad input is refused", function()
	local function no(cmd: any)
		local d, why = creation.decode(cmd)
		t.ok(d == nil and why ~= nil, tostring(cmd.name or cmd.look or cmd.stats))
	end
	no({ stats = "600000000000" })
	no({ stats = "551000000000" })
	no({ stats = "12" })
	no({ stats = "aaaaaaaaaaaa" })
	no({ look = "11111" })
	no({ look = "011111" })
	no({ look = "911111" })
	no({ name = "x" })
	no({ name = "<b>Bob</b>" })
	no({ name = string.rep("a", 21) })
	no({ trait = "brave" })
	t.eq(creation.cleanName("  Ana   Lee "), "Ana Lee")
end)

t.test("the trait hook takes over once set", function()
	creation.traits = {
		check = function(id)
			return id == "brave", "no"
		end,
		apply = function(c, id)
			c.trait = id
		end,
	}
	local st = world(creation.decode({ trait = "brave" }))
	t.eq(creation.decode({ trait = "other" }), nil)
	creation.traits = nil
	t.eq(serialize.write(st).characters.m1.trait, "brave")
end)

t.test("randomize and stepping stay in budget", function()
	local stream = rng.newStream(9, "test")
	local d = creation.default()
	for _ = 1, 50 do
		creation.randomize(d, function(n)
			return rng.nextInt(stream, 1, n)
		end)
		t.eq(stats.allocate(d.alloc), 0)
		t.ok(creation.decode(creation.encode(d, 1)))
		t.ok(#creation.figure(d.look) >= 4)
	end
	t.eq(d.name, "Lost Wanderer")
	local alloc = {}
	t.ok(not creation.adjust(alloc, "STR", -1))
	for _ = 1, 5 do
		t.ok(creation.adjust(alloc, data.order[12], 1))
	end
	t.ok(not creation.adjust(alloc, "PERCEPTION", 1))
end)
t.finish("creation_spec")
