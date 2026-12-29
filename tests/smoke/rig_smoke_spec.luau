-- R15 rigs through the real client and server scripts.
local t = require("../shared/harness")
local engine = require("./engine")

local function motors(model)
	local n = 0
	for _, d in model:GetDescendants() do
		if d.ClassName == "Motor6D" then
			n += 1
			assert(d.Part0 and d.Part1 == d.Parent, "joint wired")
		end
	end
	return n
end

t.test("party and humanoid foes use jointed R15 rigs", function()
	local E = engine.new()
	E.start()
	E.click("Slot 1: New world")
	E.step(0.5)
	local m = E.workspace.ClientRigs:FindFirstChild("m1")
	t.eq(m.PrimaryPart.Name, "HumanoidRootPart")
	t.ok(m.PrimaryPart.Anchored and not m.Head.Anchored)
	t.eq(motors(m), 15)
	E.click("Orders")
	E.click("Test fights")
	E.click("Lone guard")
	E.step(1)
	local guard
	for _, c in E.workspace.CombatView:GetChildren() do
		if c.ClassName == "Model" and motors(c) == 15 then
			guard = c
		end
	end
	t.ok(guard, "guard rig")
	local f = E.st.extra.combat.byId[guard.Name]
	f.state = "defeated"
	E.step(1)
	t.eq(guard.Head.LocalTransparencyModifier, 0.55)
	E.send({ type = "SaveQuit" })
	E.step(1.2)
	E.click("Continue")
	E.step(1)
	t.eq(motors(E.workspace.ClientRigs:FindFirstChild("m1")), 15)
	t.eq(table.concat(E.errors, "\n"), "")
	t.eq(table.concat(E.warnings, "\n"), "")
end)

t.finish("rig_smoke_spec")
