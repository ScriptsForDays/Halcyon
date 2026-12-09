-- The smallest complete hub: two tabs, three features that change the local
-- character and camera, saved settings, and everything put back on unload.
-- Run it in an executor as it is.

local build, problem = loadstring(game:HttpGet("https://raw.githubusercontent.com/ScriptsForDays/Halcyon/main/dist/Halcyon.luau"))
if not build then
	error("Halcyon did not load: " .. tostring(problem))
end
local Halcyon = build()

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local localPlayer = Players.LocalPlayer
local camera = workspace.CurrentCamera
local originalFieldOfView = camera.FieldOfView
local DEFAULT_WALK_SPEED = 16

local Window = Halcyon:CreateWindow({ Title = "Movement kit", Icon = "footprints", Folder = "MovementKit" })

local function humanoid()
	local character = localPlayer.Character
	return character and character:FindFirstChildOfClass("Humanoid")
end

local playerTab = Window:Tab({ Title = "Player", Icon = "user" })
local movement = playerTab:Section({ Title = "Movement", Icon = "footprints" })

-- The game resets WalkSpeed on every respawn, so the chosen speed is applied
-- again each time a character arrives.
local walkSpeed = DEFAULT_WALK_SPEED
local function applyWalkSpeed()
	local current = humanoid()
	if current then
		current.WalkSpeed = walkSpeed
	end
end
movement:Slider({
	Title = "Walk speed",
	Description = "Applied again after every respawn",
	Min = 16,
	Max = 120,
	Default = DEFAULT_WALK_SPEED,
	Suffix = " studs/s",
	Flag = "WalkSpeed",
	Callback = function(speed)
		walkSpeed = speed
		applyWalkSpeed()
	end,
})
local respawned = localPlayer.CharacterAdded:Connect(function(character)
	character:WaitForChild("Humanoid")
	applyWalkSpeed()
end)

local jumpConnection
movement:Toggle({
	Title = "Infinite jump",
	Description = "Jump again in mid-air",
	Flag = "InfiniteJump",
	Callback = function(on)
		if jumpConnection then
			jumpConnection:Disconnect()
			jumpConnection = nil
		end
		if on then
			jumpConnection = UserInputService.JumpRequest:Connect(function()
				local current = humanoid()
				if current then
					current:ChangeState(Enum.HumanoidStateType.Jumping)
				end
			end)
		end
	end,
})

local cameraTab = Window:Tab({ Title = "Camera", Icon = "camera" })
cameraTab:Section({ Title = "View" }):Slider({
	Title = "Field of view",
	Min = 40,
	Max = 120,
	Default = math.round(originalFieldOfView),
	Suffix = "°",
	Flag = "FieldOfView",
	Callback = function(degrees)
		camera.FieldOfView = degrees
	end,
})

Window:SettingsTab()

Window.OnUnload:Connect(function()
	respawned:Disconnect()
	if jumpConnection then
		jumpConnection:Disconnect()
	end
	camera.FieldOfView = originalFieldOfView
	local current = humanoid()
	if current then
		current.WalkSpeed = DEFAULT_WALK_SPEED
	end
end)

Window:LoadAutoload()
