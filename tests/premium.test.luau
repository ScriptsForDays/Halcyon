-- The default look: row heights, one surface per group, a tab strip that
-- fits, a rating that says its number, and no small print.
local Players = game:GetService("Players")

local window = Halcyon:CreateWindow({ Title = "Look check", Folder = "LookCheck", SavePreferences = false, Version = "v1" })
local tab = window:Tab({ Title = "Combat", Icon = "sword" })
local section = tab:Section({ Title = "Rows", Badge = "New" })

-- A 44 px row: the row's own padding counts toward it.
local plain = section:Toggle({ Title = "Plain" })
local content = plain.Frame:FindFirstChild("Content")
local padding = content:FindFirstChildOfClass("UIPadding")
local minimum = content:FindFirstChildOfClass("UISizeConstraint")
Stub.equal(minimum.MinSize.Y + padding.PaddingTop.Offset + padding.PaddingBottom.Offset, 44, "a default row is 44 px with its padding")
window:SetPersonal("Density", "Spacious")
Stub.equal(minimum.MinSize.Y + padding.PaddingTop.Offset + padding.PaddingBottom.Offset, 52, "spacious rows follow the same rule")
window:SetPersonal("Density", "Default")

-- One surface per group.
local stat = section:Stat({ Title = "Coins", Value = 5 })
local tile = Stub.find(stat.Frame, function(instance)
	return instance:FindFirstChild("Head") ~= nil and instance:FindFirstChild("Line") ~= nil
end)
Stub.equal(tile and tile.BackgroundTransparency, 1, "a stat is not a card inside its section by default")
local carded = section:Stat({ Title = "Gems", Value = 2, Style = "Card" })
local cardedTile = Stub.find(carded.Frame, function(instance)
	return instance:FindFirstChild("Head") ~= nil and instance:FindFirstChild("Line") ~= nil
end)
Stub.equal(cardedTile and cardedTile.BackgroundTransparency, 0, "Style = Card brings the tile back")
local banner = section:Banner({ Title = "News", Text = "Words only." })
local card = Stub.byName(banner.Frame, "Banner")
Stub.equal(card.BackgroundTransparency, 1, "a banner without a picture has no box")
Stub.equal(Stub.byName(card, "Tint"), nil, "and no tint")
Stub.check(card.Size.Y.Offset <= 80, "so it is only as tall as its words")
Stub.equal(Stub.byName(card, "Words").Position.X.Offset, 0, "and its words line up with the rows around it")
local pictured = section:Banner({ Title = "Art", Image = "rbxassetid://5" })
Stub.equal(Stub.byName(pictured.Frame, "Banner").BackgroundTransparency, 0, "a picture banner keeps its card")

-- The rating says its number.
local rating = section:Rating({ Title = "Rate", Max = 5, Default = 3 })
local score = Stub.byName(rating.Frame, "Score")
Stub.equal(score and score.Text, "3 / 5", "the number sits beside the stars")
rating:Set(5)
Stub.equal(score and score.Text, "5 / 5", "and follows the value")

-- Nothing is written smaller than 12 px.
section:ItemGrid({ Title = "Bag", Items = { { Title = "Sword", Rarity = "Rare", Count = 3 } } })
section:PlayerList({ Title = "Players", ShowSelf = true })
Stub.flush()
local small = {}
for _, gui in Stub.guis() do
	for _, label in gui:GetDescendants() do
		if type(label.TextSize) == "number" and label.TextSize < 12 and type(label.Text) == "string" and label.Text ~= "" then
			table.insert(small, label.Text)
		end
	end
end
Stub.equal(table.concat(small, ", "), "", "no text under 12 px")

-- A strip too narrow for its names shows icons, and keeps the open tab's name.
local bare = window:Tab({ Title = "Plainly named" })
local other = window:Tab({ Title = "Farming", Icon = "star" })
window:SetTabStyle("Top")
Stub.flush()
local strip = Stub.byName(window.navHost, "Tabs")
local layout = strip:FindFirstChildOfClass("UIListLayout")
Stub.place(strip, 0, 0, 200, 46)
layout.AbsoluteContentSize = Vector2.new(520, 46)
Stub.flush()
Stub.equal(other.buttonLabel.Visible, false, "an unopened tab shows only its icon")
Stub.equal(window.selected.buttonLabel.Visible, true, "the open tab keeps its name")
Stub.equal(bare.buttonLabel.Visible, true, "a tab without an icon keeps its name")
window:SelectTab(other)
Stub.flush()
Stub.equal(other.buttonLabel.Visible, true, "opening a tab brings its name back")
Stub.equal(tab.buttonLabel.Visible, false, "and the last one folds away")
Stub.place(strip, 0, 0, 900, 46)
Stub.flush()
Stub.equal(tab.buttonLabel.Visible, true, "with room again, every name returns")

-- The round Discord button answers touch as well as the mouse.
local invited = Halcyon:CreateWindow({ Title = "Invite check", Folder = "InviteCheck", SavePreferences = false, Profile = { Discord = "https://discord.gg/example" } })
invited:Tab({ Title = "One", Icon = "star" })
Stub.flush()
local discord = Stub.find(invited.root, function(instance)
	return instance.Name == "Discord" and instance.ClassName == "ImageButton"
end)
local press = discord and discord:FindFirstChildOfClass("UIScale")
Stub.check(press ~= nil, "the round Discord button is on the profile card")
if press then
	discord.InputBegan:Fire({ UserInputType = Enum.UserInputType.Touch, KeyCode = Enum.KeyCode.Unknown })
	Stub.equal(press.Scale, 0.92, "a finger presses it in")
	discord.InputEnded:Fire({ UserInputType = Enum.UserInputType.Touch, KeyCode = Enum.KeyCode.Unknown })
	Stub.equal(press.Scale, 1, "and lets it back out")
end
Stub.check(Players.LocalPlayer ~= nil, "the session has a player")
window:Unload()
invited:Unload()
