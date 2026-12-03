-- The Home tab: placement, identity, game row, actions and figures.
local Players = game:GetService("Players")

local gameProps: any = rawget(game :: any, "props")
gameProps.GameId = 77
gameProps.JobId = "job-here"
local workspaceProps: any = rawget(workspace :: any, "props")
workspaceProps.DistributedGameTime = 125
local playersProps: any = rawget(Players :: any, "props")
playersProps.MaxPlayers = 30

Stub.productInfo = function()
	return { Name = "Natural Disaster Survival" }
end

local function textOn(root, text)
	return Stub.find(root, function(instance)
		return instance.Text == text
	end)
end
local function anywhere(text)
	for _, gui in Stub.guis() do
		if textOn(gui, text) then
			return true
		end
	end
	return false
end
local function buttonNamed(root, text)
	local label = textOn(root, text)
	while label and label.ClassName ~= "TextButton" do
		label = label.Parent
	end
	return label
end

local window = Halcyon:CreateWindow({ Title = "Home Hub", Folder = "HomeHub", SavePreferences = false, UpdateLog = { Updates = { { Version = "1.2", Title = "Faster", Entries = {} } } } })
window:Tab({ Title = "Farm", Icon = "sword" })
local home = window:Home({ Discord = "https://discord.gg/example" })
Stub.flush()

Stub.equal(window.tabs[1], home, "Home leads the tabs even when made later")
Stub.equal(window.selected, home, "and the hub opens on it")
Stub.equal(window:Home(), home, "asking twice gives the same tab")
Stub.check(home.Section ~= nil, "it is an ordinary tab a developer can add to")

local page = home.page
Stub.check(textOn(page, "Welcome, Tester") ~= nil, "it greets the player by display name")
Stub.check(textOn(page, "Natural Disaster Survival") ~= nil, "it names the game")
Stub.check(textOn(page, "1/30 players") ~= nil, "it counts the players against the maximum")
-- The ring is one unbroken circle: arcs drawn in halves leave visible joins.
local ring = Stub.byName(page, "AvatarRing")
Stub.check(ring ~= nil and ring:FindFirstChildOfClass("UIStroke") ~= nil, "the avatar sits in a ring")
Stub.check(Stub.byName(ring, "Arc") == nil, "drawn as a single stroke, with no halves to join")

window.access.ExpiresAt, window.access.Keyless = os.time() + 3600, nil
window.home.redraw()
Stub.check(Stub.find(page, function(instance)
	return type(instance.Text) == "string" and string.find(instance.Text, "left", 1, true) ~= nil
end) ~= nil, "an expiring key says how long is left")

-- A key system's no-key tier is not "a key".
window.access.NoKey, window.access.ExpiresAt = true, nil
window.home.redraw()
Stub.check(not Stub.find(page, function(instance)
	return type(instance.Text) == "string" and string.find(instance.Text, `{window:GetTier()} key`, 1, true) ~= nil
end), "a tier that needs no key is named without the word key")
window.access.NoKey = nil
window.home.redraw()

-- Discord is a full button like its neighbours: logo, words, its own blue.
local discord = buttonNamed(page, "Join the Discord")
Stub.check(discord ~= nil, "Home has a Join the Discord button")
if discord then
	local mark = Stub.find(discord, function(instance)
		return instance.ClassName == "ImageLabel"
	end)
	Stub.check(mark ~= nil and string.find(mark.Image, "132364423955781", 1, true) ~= nil, "with the Discord logo on it")
	Stub.equal(discord.BackgroundColor3:ToHex(), "5865f2", "in Discord's blue")
	Stub.equal(discord.BackgroundTransparency, 0, "filled, not an outline")
	local news = buttonNamed(page, "What's new in 1.2")
	Stub.check(news ~= nil and news.Parent == discord.Parent, "it shares a line with What's new")
	Stub.equal(news and news.Size.Y.Offset, discord.Size.Y.Offset, "at the same height")
	Stub.equal(news and news.Size.X.Offset, discord.Size.X.Offset, "and the same width")
	Stub.click(discord)
	Stub.advance(1)
	Stub.check(Stub.clipboard == "https://discord.gg/example", "pressing it copies the invite when the app does not answer")
end

local function mentions(root, part)
	return Stub.find(root, function(instance)
		return type(instance.Text) == "string" and string.find(instance.Text, part, 1, true) ~= nil
	end) ~= nil
end
Stub.check(mentions(page, "@TestUser"), "the username sits under the greeting")
window:SetAnonymous(true)
Stub.check(not mentions(page, "Tester") and not mentions(page, "TestUser"), "anonymous mode hides the name at once")
Stub.check(textOn(page, "Welcome") ~= nil, "and still greets")
window:SetAnonymous(false)
Stub.check(mentions(page, "@TestUser"), "turning it off brings the name back")

-- Home only uses icons that ship inside the library: the full pack is
-- downloaded, and a failed download would leave the button blank.
for _, title in { "Rejoin", "Server hop" } do
	local picture = Stub.find(buttonNamed(page, title), function(instance)
		return instance.ClassName == "ImageLabel"
	end)
	Stub.check(picture ~= nil and picture.Image ~= nil and picture.Image ~= "", `{title} has its icon without any download`)
end

-- Rejoin asks twice, and alone it uses Teleport: the server would close.
local rejoin = buttonNamed(page, "Rejoin")
Stub.click(rejoin)
Stub.equal(#Stub.teleports, 0, "one press does not rejoin")
Stub.click(rejoin)
Stub.equal(#Stub.teleports, 1, "a second press does")
Stub.equal(Stub.teleports[1].method, "Teleport", "alone, it rejoins the place")
Stub.advance(4)

local other = Instance.new("Player")
other.Name = "Neighbour"
other.Parent = Players
Stub.advance(1.5)
Stub.check(textOn(page, "2/30 players") ~= nil, "the player count follows who is there")
Stub.click(rejoin)
Stub.click(rejoin)
Stub.equal(Stub.teleports[2].method, "TeleportToPlaceInstance", "with company it returns to this server")
Stub.equal(Stub.teleports[2].jobId, "job-here", "the same one")
Stub.advance(4)

-- Server hop skips this server and full ones.
Stub.request = function()
	return { StatusCode = 200, Body = '{"data":[{"id":"job-here","playing":2,"maxPlayers":30},{"id":"full","playing":30,"maxPlayers":30},{"id":"roomy","playing":4,"maxPlayers":30}]}' }
end
local hop = buttonNamed(page, "Server hop")
Stub.click(hop)
Stub.click(hop)
Stub.advance(1)
Stub.equal(Stub.teleports[3] and Stub.teleports[3].jobId, "roomy", "server hop picks a server with room")
Stub.advance(4)
Stub.request = function()
	return { StatusCode = 200, Body = "not a list" }
end
Stub.click(hop)
Stub.click(hop)
Stub.advance(1)
Stub.equal(#Stub.teleports, 3, "a bad list teleports nowhere")
Stub.check(anywhere("No other server has room"), "and says so")

local whats = buttonNamed(page, "What's new in 1.2")
Stub.check(whats ~= nil, "the newest release has a button")
if whats then
	Stub.click(whats)
	Stub.equal(window.selected, window.updateLog.tab, "and it opens the update log")
	window:SelectTab(home)
end

local copy = buttonNamed(page, "Copy join")
Stub.click(copy)
local copied = Stub.clipboard
Stub.check(copied ~= nil and string.find(copied, "job-here", 1, true) ~= nil, "Copy join puts this server's code on the clipboard")

Stub.advance(1.5)
local figures = window.home.figures
Stub.equal(figures:Get("session"), "2m", "the session figure is this client's time in the server")

-- Every block can be left out.
local bare = Halcyon:CreateWindow({ Title = "Bare Hub", Folder = "BareHub", SavePreferences = false })
local plain = bare:Home({ Identity = false, Game = false, Rejoin = false, ServerHop = false, CopyJoin = false, Performance = false, Updates = false })
Stub.flush()
Stub.check(textOn(plain.page, "Rejoin") == nil and textOn(plain.page, "Welcome, Tester") == nil and Stub.byName(plain.page, "AvatarRing") == nil, "false leaves a block out")

-- A failed name lookup keeps the plain fallback, and a late one cannot error after unload.
Stub.productInfo = function()
	error("offline")
end
local quiet = Halcyon:CreateWindow({ Title = "Quiet Hub", Folder = "QuietHub", SavePreferences = false })
local fallback = quiet:Home()
Stub.flush()
Stub.check(textOn(fallback.page, "Place 1") ~= nil, "without a name it shows the place number")
quiet:Unload()
bare:Unload()
window:Unload()
Stub.advance(3)
