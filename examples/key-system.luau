-- A hub behind a key prompt with two tiers. Free keys open the basics; a paid
-- key also opens the section marked for it. The prompt runs on the player's
-- machine, so it sorts honest users into tiers and protects nothing: anything
-- that must stay private has to be checked by your own server.

local build, problem = loadstring(game:HttpGet("https://raw.githubusercontent.com/ScriptsForDays/Halcyon/main/dist/Halcyon.luau"))
if not build then
	error("Halcyon did not load: " .. tostring(problem))
end
local Halcyon = build()

local Lighting = game:GetService("Lighting")

local original = { Brightness = Lighting.Brightness, ClockTime = Lighting.ClockTime, GlobalShadows = Lighting.GlobalShadows }

local Window = Halcyon:CreateWindow({
	Title = "Lighting kit",
	Icon = "sun",
	Folder = "LightingKit",
	KeySystem = {
		Note = "Free keys are posted in the Discord each day.",
		Discord = "https://discord.gg/yourcode",
		Tiers = {
			-- Lowest first. A key for a higher tier opens the lower ones too.
			{ Name = "Free", Keys = { "FREE-KEY" }, Duration = 86400 },
			{ Name = "Paid", Keys = { "PAID-KEY" } },
		},
	},
})
-- The player can close the prompt, and then there is no window.
if not Window then
	return
end

local world = Window:Tab({ Title = "World", Icon = "globe" })

local sky = world:Section({ Title = "Sky" })
sky:Toggle({
	Title = "Full bright",
	Description = "Lifts the brightness and turns shadows off",
	Flag = "FullBright",
	Callback = function(on)
		Lighting.Brightness = if on then 3 else original.Brightness
		Lighting.GlobalShadows = if on then false else original.GlobalShadows
	end,
})

-- Tier locks the whole section under one cover for players below it.
local time = world:Section({ Title = "Time of day", Tier = "Paid", LockHint = "Paid keys choose the hour" })
time:Slider({
	Title = "Hour",
	Min = 0,
	Max = 24,
	Step = 0.5,
	Default = math.round(original.ClockTime * 2) / 2,
	Flag = "Hour",
	Callback = function(hour)
		Lighting.ClockTime = hour
	end,
})

Window:SettingsTab()

Window.OnUnload:Connect(function()
	for property, value in original do
		Lighting[property] = value
	end
end)

Window:LoadAutoload()
