-- One hub for several games. The Home tab and the settings are the same
-- everywhere; the rest comes from the function listed for the game the player
-- is in, or from Default in any other game. Replace the place ids with your
-- own games'.

local build, problem = loadstring(game:HttpGet("https://raw.githubusercontent.com/ScriptsForDays/Halcyon/main/dist/Halcyon.luau"))
if not build then
	error("Halcyon did not load: " .. tostring(problem))
end
local Halcyon = build()

local Players = game:GetService("Players")

local localPlayer = Players.LocalPlayer
local OBBY_PLACE, TYCOON_PLACE = 1818, 5591597781

-- Configs are kept per game, so a speed saved in one game is not loaded in
-- another.
local Window = Halcyon:CreateWindow({
	Title = "Game kit",
	Icon = "gamepad-2",
	Folder = "GameKit",
	Configs = { PerGame = "Place" },
})

Window:Home()

local function rootPart()
	local character = localPlayer.Character
	return character and character:FindFirstChild("HumanoidRootPart")
end

-- Build fills the tab over the next few frames, so a long tab does not stall
-- the game while the hub opens.
local function obby(window)
	window:Tab({
		Title = "Checkpoints",
		Icon = "flag",
		Build = function(tab)
			local saved
			local section = tab:Section({ Title = "Position" })
			section:Button({
				Title = "Save position",
				Callback = function()
					local root = rootPart()
					saved = root and root.CFrame
				end,
			})
			section:Button({
				Title = "Return to saved position",
				Callback = function()
					local root = rootPart()
					if not (root and saved) then
						window:Notify({ Title = "Nothing saved yet", Content = "Press Save position first.", Kind = "warning" })
						return
					end
					root.CFrame = saved
				end,
			})
		end,
	})
end

local function tycoon(window)
	window:Tab({
		Title = "Plot",
		Icon = "factory",
		Build = function(tab)
			tab:Section({ Title = "Owner" }):Paragraph({
				Title = localPlayer.DisplayName,
				Content = "Add this game's own controls here.",
			})
		end,
	})
end

local function anyGame(window)
	window:Tab({ Title = "Info", Icon = "info" }):EmptyState({
		Title = "No extras for this game",
		Text = "Home and Settings still work here.",
	})
end

Window:LoadGame({
	[OBBY_PLACE] = obby,
	[TYCOON_PLACE] = tycoon,
	Default = anyGame,
})

Window:SettingsTab()
-- LoadAutoload waits for every Build to finish before it restores values.
Window:LoadAutoload()
