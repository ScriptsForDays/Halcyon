-- A hub laid out for a phone. Tabs sit in a bar at the bottom where a thumb
-- reaches, rows are spaced for fingers, nothing depends on a keyboard, and a
-- quick bar keeps the two switches used during play on screen while the
-- window is closed. It works the same on a computer.

local build, problem = loadstring(game:HttpGet("https://raw.githubusercontent.com/ScriptsForDays/Halcyon/main/dist/Halcyon.luau"))
if not build then
	error("Halcyon did not load: " .. tostring(problem))
end
local Halcyon = build()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local localPlayer = Players.LocalPlayer
local camera = workspace.CurrentCamera
local originalZoom = localPlayer.CameraMaxZoomDistance

local Window = Halcyon:CreateWindow({
	Title = "Pocket kit",
	Icon = "smartphone",
	Folder = "PocketKit",
	TabStyle = "Dock",
	Density = "Spacious",
	TextSize = "Large",
	-- A phone has no menu key; the round button reopens the window.
	OpenButton = true,
})

local playerTab = Window:Tab({ Title = "Player", Icon = "user" })
local movement = playerTab:Section({ Title = "Movement" })

-- Noclip has to be applied every physics step. The character's parts are
-- listed once and kept up to date, so each step only walks that list, and
-- everything stops the moment the switch goes off or the hub unloads.
local noclipConnections = {}
local function setNoclip(on)
	for _, connection in noclipConnections do
		connection:Disconnect()
	end
	table.clear(noclipConnections)
	if not on then
		return
	end
	local parts = {}
	local function track(character)
		table.clear(parts)
		for _, part in character:GetDescendants() do
			if part:IsA("BasePart") then
				table.insert(parts, part)
			end
		end
		table.insert(noclipConnections, character.DescendantAdded:Connect(function(part)
			if part:IsA("BasePart") then
				table.insert(parts, part)
			end
		end))
	end
	if localPlayer.Character then
		track(localPlayer.Character)
	end
	table.insert(noclipConnections, localPlayer.CharacterAdded:Connect(track))
	table.insert(noclipConnections, RunService.Stepped:Connect(function()
		for _, part in parts do
			part.CanCollide = false
		end
	end))
end
local noclip = movement:Toggle({
	Title = "Noclip",
	Description = "Walk through walls",
	Flag = "Noclip",
	Callback = setNoclip,
})

local spinStep
local spin = movement:Toggle({
	Title = "Look around",
	Description = "Turns the camera slowly round the character",
	Flag = "LookAround",
	Callback = function(on)
		if spinStep then
			spinStep:Disconnect()
			spinStep = nil
		end
		if on then
			spinStep = RunService.PreRender:Connect(function(step)
				camera.CFrame *= CFrame.Angles(0, step * 0.5, 0)
			end)
		end
	end,
})

local cameraTab = Window:Tab({ Title = "Camera", Icon = "camera" })
cameraTab:Section({ Title = "Zoom" }):Slider({
	Title = "Furthest zoom",
	Min = 20,
	Max = 400,
	Step = 10,
	Default = math.clamp(math.round(originalZoom / 10) * 10, 20, 400),
	Suffix = " studs",
	Flag = "MaxZoom",
	Callback = function(distance)
		localPlayer.CameraMaxZoomDistance = distance
	end,
})

Window:QuickBar({ Items = { noclip, spin } })
Window:SettingsTab()

Window.OnUnload:Connect(function()
	setNoclip(false)
	if spinStep then
		spinStep:Disconnect()
	end
	localPlayer.CameraMaxZoomDistance = originalZoom
end)

Window:LoadAutoload()
