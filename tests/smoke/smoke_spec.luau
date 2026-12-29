-- Runs the real server and client scripts together in a stand-in engine.

local t = require("../shared/harness")
local engine = require("./engine")

local function clean(E)
	t.eq(table.concat(E.errors, "\n"), "", "script errors")
	t.eq(table.concat(E.warnings, "\n"), "", "caught errors")
end

t.test("touch session: create, play, fight, save and continue", function()
	local E = engine.new()
	E.start()
	clean(E)
	E.click("Slot 1: New world")
	t.ok(#E.workspace.Cells:GetChildren() >= 4, "cells built")
	clean(E)
	E.click("View")
	E.click("Pause")
	local tap = E.input("Touch")
	E.aimX, E.aimZ = 330, 830
	E.services.UserInputService.InputBegan:Fire(tap, false)
	E.services.UserInputService.InputEnded:Fire(tap, false)
	E.step(0.3)
	E.click("Resume")
	E.click("View")
	E.click("Orders")
	E.click("Test fights")
	E.click("Hound pack")
	E.send({ type = "IssueOrder", member = "all", kind = "Attack" })
	E.step(8)
	E.send({ type = "Attack" })
	E.send({ type = "Dodge", dx = 1, dz = 0 })
	clean(E)
	E.step(1)
	E.send({ type = "TestFight", kind = "wipe" })
	E.step(2)
	E.click("Menu")
	E.click("Save and quit")
	E.step(1)
	E.click("Continue")
	E.step(1)
	clean(E)
	for _, fn in E.close do
		E.spawn(fn)
	end
	E.step(1)
	clean(E)
end)

t.test("controller session and hot-plug", function()
	local E = engine.new({ console = true })
	E.start()
	E.press("ButtonA")
	E.step(0.5)
	E.press("DPadUp")
	t.ok(E.find("Pause to read"), "system menu opens")
	E.press("ButtonB")
	E.press("DPadUp", 0.8)
	t.ok(E.find("Game menu"), "game menu opens")
	E.press("ButtonB")
	E.press("ButtonSelect")
	E.press("ButtonA")
	E.press("ButtonX")
	E.press("DPadDown")
	E.press("ButtonB")
	E.press("ButtonSelect")
	E.services.UserInputService.GamepadDisconnected:Fire(E.Enum.UserInputType.Gamepad1)
	E.services.UserInputService.GamepadConnected:Fire(E.Enum.UserInputType.Gamepad2)
	E.press("DPadUp", 0.1, "Gamepad2")
	t.ok(E.find("Pause to read"), "second controller works")
	clean(E)
end)

t.test("a storage outage is survivable", function()
	local E = engine.new()
	E.start()
	E.click("Slot 1: New world")
	E.storeDown = true
	E.send({ type = "SaveQuit" })
	E.step(5)
	t.ok(E.find("Errors:"), "dev badge shows")
	E.storeDown = false
	E.send({ type = "SaveQuit" })
	E.step(1)
	t.ok(E.find("Continue"), "saved after recovery")
	t.eq(#E.errors, 0)
end)

t.test("menus by touch", function()
	local E = engine.new()
	local last
	E.start()
	E.click("Slot 1: New world")
	E.click("System")
	t.ok(E.find("Perception"), "stats: " .. E.dump())
	E.click("Show growth")
	E.click("Pause to read")
	E.click("Resume")
	E.click("Pack")
	E.click("Test: add wood")
	E.click("Filter")
	E.click("[ ]")
	E.click("Done")
	E.click("Wood")
	E.click("Give 1")
	E.click("Paths")
	E.click("Path of the Bow")
	E.click("Back")
	E.click("Journal")
	E.click("Show people")
	E.click("Map")
	t.ok(E.find("You are in"), "map")
	E.click("Messages")
	E.click("Close")
	E.click("Inspect")
	E.click("Young collector")
	E.click("Life")
	E.click("Back")
	E.click("Close")
	E.click("Sneak")
	t.ok(E.find("Sneak on"), "sneaking")
	for _, name in { "World rules", "Settings", "Field Guide" } do
		E.click("Menu")
		E.click(name)
		t.ok(not E.find("Loading"), name)
		if name == "Settings" then
			E.click("Vision cones")
		end
		E.click("Close")
	end
	-- Walk to the trader.
	local remotes = E.services.ReplicatedStorage.SystemLandsRemotes
	remotes.Event.OnClientEvent:Connect(function(list)
		for _, e in list do
			if e.type == "Snapshot" then
				last = e
			end
		end
	end)
	E.step(0.5)
	local function walk(id)
		for _ = 1, 60 do
			local me = last.members[1]
			for _, p in last.stealth.people do
				if p.id == id then
					local dx, dz = p.x - me.x, p.z - me.z
					local d = math.sqrt(dx * dx + dz * dz)
					if d < 1.5 then
						E.send({ type = "Steer", dx = 0, dz = 0 })
						E.step(0.6)
						return
					end
					E.send({ type = "Steer", dx = dx / d, dz = dz / d })
				end
			end
		end
		error("could not reach " .. id)
	end
	walk("npc.brenna_hollis")
	E.click("Interact")
	E.click("Let's trade")
	E.click("each")
	E.click("Buy 1")
	E.click("Sell")
	E.click("Close")
	walk("npc.tavi_orrel")
	E.click("Interact")
	E.click("What happened")
	E.click("Goodbye")
	t.ok(not E.find("Goodbye"), "dialogue closed")
	clean(E)
end)

t.test("menus and sneaking by controller", function()
	local E = engine.new({ console = true })
	E.start()
	E.press("ButtonA")
	E.step(0.5)
	E.press("DPadUp")
	for _ = 1, 6 do
		E.press("ButtonR1")
		E.press("DPadDown")
		E.press("ButtonR2")
	end
	E.press("ButtonY")
	E.press("ButtonY")
	E.press("ButtonB")
	E.press("ButtonY")
	E.press("ButtonA")
	E.press("ButtonR1")
	E.press("ButtonB")
	E.press("ButtonB")
	E.press("ButtonR2")
	t.ok(E.find("Clear orders"), "RT opens orders")
	E.press("ButtonB")
	local uis = E.services.UserInputService
	local rt = E.input("Gamepad1", "ButtonR2")
	uis.InputBegan:Fire(rt, false)
	E.press("ButtonX")
	uis.InputEnded:Fire(rt, false)
	E.step(0.5)
	t.ok(E.find("Sneaking:"), "RT + X sneaks: " .. E.dump())
	t.ok(not E.find("Clear orders"), "no orders after chord")
	E.send({ type = "TestFight", kind = "lone" })
	E.step(1)
	t.ok(#E.workspace.StealthView:GetChildren() > 2, "cones drawn")
	E.press("ButtonSelect")
	E.press("ButtonR3")
	E.step(1)
	clean(E)
end)

t.finish("smoke_spec")
