-- Stealth actions through the real client and server scripts.
local t = require("../shared/harness")
local engine = require("./engine")

local function watch(E)
	local box = {}
	E.services.ReplicatedStorage.SystemLandsRemotes.Event.OnClientEvent:Connect(function(list)
		for _, e in list do
			if e.type == "Snapshot" then
				box.s = e
			end
		end
	end)
	return box
end

t.test("plan an ambush, carry and set down by touch", function()
	local E = engine.new()
	E.start()
	E.click("Slot 1: New world")
	local box = watch(E)
	E.click("Orders")
	E.click("Test fights")
	E.click("Lone guard")
	E.step(0.5)
	E.click("Orders")
	E.click("Distract")
	E.step(1.5)
	E.step(20)
	E.click("Orders")
	E.click("Ambush")
	E.click("Leader: choose")
	E.click("Knock out Barkcutter")
	E.click("Trigger")
	E.click("Set ambush")
	E.step(12)
	t.ok(E.find("1/1 in position"), "in position: " .. E.dump())
	E.click("Start ambush")
	E.step(2)
	t.eq(box.s.combat.foes[1].state, "ko")
	E.click("Pick up")
	E.step(1.5)
	t.ok(E.find("Carrying Barkcutter"), "carrying: " .. E.dump())
	E.click("Set down")
	E.step(1)
	t.ok(not E.find("Carrying Barkcutter"), "set down")
	E.send({ type = "SaveQuit" })
	E.step(1)
	E.click("Continue")
	E.step(1)
	t.eq(box.s.combat.foes[1].state, "ko", "kept across reload")
	t.eq(table.concat(E.errors, "\n"), "")
	t.eq(table.concat(E.warnings, "\n"), "")
end)

t.finish("stealth_smoke_spec")
