--!strict
-- Client entry for S0: shows the build label with the tag count and the baseline performance readout.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RobloxShared = ReplicatedStorage:WaitForChild("RobloxShared")
local remotes = require(RobloxShared.remotes)
local perfOverlay = require(script.Parent.perf_overlay)

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local gui = Instance.new("ScreenGui")
gui.Name = "SystemLandsS0"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.Parent = playerGui

local buildLabel = Instance.new("TextLabel")
buildLabel.Name = "BuildLabel"
buildLabel.AnchorPoint = Vector2.new(0, 0)
buildLabel.Position = UDim2.fromOffset(12, 12)
buildLabel.Size = UDim2.fromOffset(420, 56)
buildLabel.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
buildLabel.BackgroundTransparency = 0.25
buildLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
buildLabel.Font = Enum.Font.GothamMedium
buildLabel.TextSize = 18
buildLabel.TextWrapped = true
buildLabel.Text = "System Lands: waiting for server..."
buildLabel.Parent = gui

perfOverlay.start(gui)

local commandRemote, eventRemote = remotes.waitFor()

eventRemote.OnClientEvent:Connect(function(list: any)
	if type(list) ~= "table" then
		return
	end
	for _, event in list do
		if type(event) == "table" and event.type == "BuildInfo" then
			buildLabel.Text = tostring(event.label)
		end
	end
end)

commandRemote:FireServer({ type = "RequestBuildInfo" })
