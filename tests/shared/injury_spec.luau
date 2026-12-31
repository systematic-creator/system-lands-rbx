--!strict
local t = require("./harness")
local m = require("../../shared/sim/survival/injury")
local codec = require("../../shared/save/codec")

local function fight(hp: number, roll: number, revived: boolean?, first: boolean?, c: any?, n: number?): any
	return m.afterFight(
		c or {},
		{
			number = n or 1,
			first = first == true,
			downed = hp == 0,
			revived = revived == true,
			hp = hp,
			maxHp = 100,
		},
		"Standard",
		function()
			return roll
		end
	)
end
local function yes(_items: any): boolean
	return true
end
local function sleep(c: any): any
	return m.advance(c, 0, "sleep")
end
local function reload(c: any): any
	return (codec.decode(codec.encode(c)))
end

t.test("legacy save, bruise thresholds and rest", function()
	local c = reload({ cond = { hp = 51 } })
	t.eq(fight(51, 0, false, false, c).wound, nil)
	t.eq(m.effects(c, "Standard").speed, 1)
	for _, hp in { 25, 50 } do
		local b = fight(hp, 0)
		t.eq(b.wound.id, "wound.bruise")
		t.eq(m.advance(b, 1200).wound.id, "wound.bruise")
		t.eq(m.advance(b, 0, "rest").wound, nil)
	end
end)

t.test("low health and revival, bandage and day boundaries", function()
	local leg = fight(24, 0.49)
	local arm = fight(80, 0.5, true)
	t.eq(leg.wound.id, "wound.sore_leg")
	t.eq(arm.wound.id, "wound.sore_arm")
	t.eq(m.effects(leg, "Standard").speed, 0.9)
	t.eq(m.effects(arm, "Standard").attackTime, 1.1)
	for _, c in { leg, arm } do
		t.ok(m.advance(c, 1199).wound)
		t.eq(m.advance(c, 1200).wound, nil)
		local treated = m.treat(c, "wound", 3, yes, function(items)
			t.eq(items["item.bandage"], 1)
			t.eq(items["item.herbal_poultice"], nil)
			return true
		end)
		local e = m.effects(treated, "Standard")
		t.eq(e.speed, if c == leg then 0.95 else 1)
		t.eq(e.attackTime, if c == arm then 1.05 else 1)
		t.eq(m.advance(reload(m.advance(treated, 599)), 1).wound, nil)
	end
end)

t.test("first-fight sore leg, severity, single roll and serious recovery", function()
	local first = fight(0, 0, false, true)
	t.eq(first.wound.id, "wound.sore_leg")
	t.eq(first.injury, nil)
	t.eq(m.chance(5.5, "Standard"), 19.5)
	t.eq(m.chance(25, "Relaxed"), 5)
	t.eq(m.chance(5, "Harsh"), 30)
	local c = fight(0, 0.2)
	t.eq(c.injury, nil)
	t.eq(fight(0, 0, false, false, reload(c)).injury, nil)
	local e = m.effects(c, "Standard")
	t.eq(e.canSprint, false)
	t.eq(e.attackTime, 1.2)
	t.eq(e.gatherTime, 1.2)
	t.eq(e.speed, 0.9)
	t.ok(sleep(sleep(c)).wound)
	t.eq(sleep(sleep(sleep(c))).wound, nil)
	local treated = m.treat(c, "wound", 3, yes, yes)
	t.eq(m.effects(treated, "Standard").speed, 1)
	t.ok(sleep(treated).wound)
	t.eq(sleep(sleep(treated)).wound, nil)
end)

t.test("medicine consumes once on completion and heals after two later sleeps", function()
	local c = fight(0, 0)
	local spent = 0
	local function take(items: any)
		t.eq(items["item.bandage"], 1)
		t.eq(items["item.herbal_poultice"], 1)
		spent += 1
		return true
	end
	t.eq(sleep(c).injury.points, 4)
	t.eq(m.treat(c, "injury", 2.99, yes, take), c)
	t.eq(
		m.treat(c, "injury", 3, function()
			return false
		end, take),
		c
	)
	t.eq(spent, 0)
	local treated = m.treat(c, "injury", 3, yes, take)
	t.eq(c.injury.points, 4)
	t.eq(treated.injury.points, 2)
	t.eq(m.treat(treated, "injury", 3, yes, take), treated)
	t.eq(spent, 1)
	local later = sleep(reload(treated))
	t.eq(later.injury.points, 1)
	t.eq(sleep(later).injury, nil)
end)

t.test("brace and four paid visits across reloads", function()
	local arm = m.effects(fight(0, 0), "Harsh").mods
	t.eq(arm.STR, -2)
	t.eq(arm.DEX, -2)
	local draws = { 0, 0.5 }
	local c = m.afterFight(
		{},
		{ number = 2, first = false, downed = true, revived = false, hp = 10, maxHp = 100 },
		"Standard",
		function()
			return assert(table.remove(draws, 1))
		end
	)
	c = reload(m.brace(c, true))
	t.eq(c.injury.points, 4)
	t.eq(m.effects(c, "Relaxed").mods.AGILITY, -0.5)
	t.eq(m.effects(m.brace(c, false), "Standard").mods.REFLEX, -2)
	t.eq(m.visit(c, 1, 9), c)
	local money = 40
	for day = 1, 4 do
		c, money = m.visit(c, day, money)
		t.eq(money, 40 - 10 * day)
		c = reload(c)
		if day < 4 then
			t.eq(c.injury.points, 4 - day)
			t.eq(m.effects(c, "Standard").mods.REFLEX, -0.25 * (4 - day))
			t.eq(m.visit(c, day, 40), c)
		end
	end
	t.eq(c.injury, nil)
	local again = fight(0, 0, false, false, c, 3)
	t.eq(m.visit(again, 4, 10), again)
end)
t.finish("injury_spec")
