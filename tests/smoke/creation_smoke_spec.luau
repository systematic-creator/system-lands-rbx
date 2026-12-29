-- World settings and character creation through the real client and server scripts.
local t = require("../shared/harness")
local engine = require("./engine")

local function rig(E)
	return E.workspace.ClientRigs:FindFirstChild("m1")
end
local function side(E, text, which)
	local row = E.find(text, "TextButton")
	assert(row, "no row " .. text)
	for _, c in row.Parent:GetChildren() do
		if c.Name == which and c.Position.Y.Offset == row.Position.Y.Offset then
			c.Activated:Fire()
			E.step(0.1)
			return
		end
	end
	error("no " .. which)
end
local function typeName(E, text)
	E.click("Type a name")
	local box = E.typing
	assert(box, "name field focused")
	box.Text = text
	E.typing = nil
	box.FocusLost:Fire(true)
	E.step(0.2)
end
local function clean(E)
	t.eq(table.concat(E.errors, "\n"), "")
	t.eq(table.concat(E.warnings, "\n"), "")
end

t.test("touch: settings, creation, reload", function()
	local E = engine.new({ opening = true })
	E.start()
	E.click("Slot 1: New world")
	t.ok(E.find("World settings"), E.dump())
	E.click("Back")
	t.ok(E.find("Slot 1: New world"), "back to the list")
	E.click("Slot 1: New world")
	E.click("Story:")
	t.ok(E.find("Your character"), E.dump())
	t.eq(E.st, nil)
	E.click("Randomize")
	E.click("Back")
	E.click("Story:")
	E.click("Hair or headwear")
	local before = E.find("Hair or headwear").Text
	side(E, "Hair or headwear", "More")
	side(E, "Hair or headwear", "Less")
	t.eq(E.find("Hair or headwear").Text, before)

	E.banned = "Rude"
	typeName(E, "Rude")
	E.click("Start")
	E.step(1.2)
	t.eq(E.st, nil)
	t.ok(E.find("isn't allowed"), E.dump())
	typeName(E, "Mira")
	E.click("Next: stats")
	E.click("Fighter")
	side(E, "Strength 8", "Less")
	side(E, "Perception 5", "More")
	t.ok(E.find("Perception 6 (+1)"), E.dump())
	E.click("Start")
	E.step(1)
	t.ok(E.find("Awakening Clearing"), E.dump())
	t.eq(E.st.party.members[1].name, "Mira")
	t.eq(E.st.extra.combat.byId.m1.stats.STR, 7)
	t.eq(E.st.extra.combat.taken, 0.75)
	local count = #rig(E):GetChildren()
	t.ok(count >= 4, "dressed rig")
	E.send({ type = "SaveQuit" })
	E.step(1.2)
	E.click("Continue")
	E.step(1)
	t.eq(E.st.party.members[1].name, "Mira")
	t.eq(E.st.extra.combat.byId.m1.stats.PERCEPTION, 6)
	t.eq(#rig(E):GetChildren(), count)
	clean(E)
end)

t.test("controller: the whole flow on the pad", function()
	local E = engine.new({ opening = true, console = true })
	E.start()
	E.press("ButtonA")
	t.ok(E.find("> Standard:"), E.dump())
	E.press("ButtonB")
	t.ok(E.find("Slot 1: New world"), E.dump())
	E.press("ButtonA")
	E.press("ButtonA")
	t.ok(E.find("> Start (Y)"), E.dump())
	for _ = 1, 3 do
		E.press("DPadDown")
	end
	E.press("DPadRight")
	t.ok(E.find("> Name: Ash"), E.dump())
	E.press("ButtonR1")
	t.ok(E.find("[Stats]"), E.dump())
	for _ = 1, 4 do
		E.press("DPadDown")
	end
	E.press("ButtonA")
	t.ok(E.find("0 points left"), E.dump())
	E.press("ButtonY")
	E.step(1)
	t.ok(E.st, E.dump())
	t.eq(E.st.party.members[1].name, "Ash")
	t.eq(E.st.extra.combat.byId.m1.stats.STR, 8)
	clean(E)
end)

t.finish("creation_smoke_spec")
