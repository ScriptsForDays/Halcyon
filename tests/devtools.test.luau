-- Tabs built over later frames, and one hub that serves several games.
rawget(game, "props").GameId = 77

local function newHub(name)
	return Halcyon:CreateWindow({ Title = name, Folder = name, SavePreferences = false })
end
local function textOn(root, part)
	return Stub.find(root, function(instance)
		return type(instance.Text) == "string" and string.find(instance.Text, part, 1, true) ~= nil
	end) ~= nil
end

-- The open tab builds at once; the rest wait their turn.
local window = newHub("QueueCheck")
local first, second = {}, {}
window:Tab({ Title = "First", Build = function(tab)
	first.toggle = tab:Section({ Title = "A" }):Toggle({ Title = "One", Flag = "One" })
end })
window:Tab({ Title = "Later", Build = function(tab)
	local section = tab:Section({ Title = "B" })
	second.a = section:Toggle({ Title = "Two", Flag = "Two" })
	second.b = section:Toggle({ Title = "Three", Flag = "Three" })
	second.c = section:Toggle({ Title = "Four", Flag = "Four" })
end })
local built = false
window:WhenBuilt(function()
	built = true
end)
Stub.check(first.toggle ~= nil, "the open tab is built straight away")
Stub.check(second.a == nil and not built, "a tab behind it is not built yet")
Stub.flush()
Stub.advance(1)
Stub.check(second.c ~= nil, "and is built over the next frames")
Stub.check(built, "WhenBuilt hears when the queue is done")
local ran = false
window:WhenBuilt(function()
	ran = true
end)
Stub.flush()
Stub.check(ran, "with nothing left to build it runs at once")

-- With no time to spare each frame builds one row, and opening finishes it.
local slow = newHub("SlowCheck")
slow.builder.budget = 0
slow:Tab({ Title = "Open", Build = function() end })
local rows = {}
local heavy = slow:Tab({ Title = "Heavy", Build = function(tab)
	local section = tab:Section({ Title = "C" })
	for index = 1, 3 do
		rows[index] = section:Toggle({ Title = `Row {index}`, Flag = `Row{index}` })
	end
end })
Stub.flush()
Stub.check(slow.Flags.Row1 ~= nil and slow.Flags.Row3 == nil, "a build pauses between rows when its time is up")
slow:SelectTab(heavy)
Stub.check(slow.Flags.Row3 ~= nil and rows[3] ~= nil, "opening the tab finishes it at once")

-- Saved settings wait for the rows they belong to.
local saver = newHub("SaveCheck")
saver:Tab({ Title = "A", Build = function(tab)
	tab:Section({ Title = "A" }):Toggle({ Title = "Keep", Flag = "Keep" })
end })
saver:Tab({ Title = "B", Build = function(tab)
	tab:Section({ Title = "B" }):Toggle({ Title = "Farm", Flag = "Farm" })
end })
Stub.equal(saver:GetValues().Farm, false, "reading values finishes the queue first")
saver.Flags.Farm:Set(true)
saver:SaveConfig("main")
saver:SetAutoload("main")
saver:Unload()
local resumed = newHub("SaveCheck")
resumed.builder.budget = 0
local farmed = {}
resumed:Tab({ Title = "A", Build = function(tab)
	tab:Section({ Title = "A" }):Toggle({ Title = "Keep", Flag = "Keep" })
end })
resumed:Tab({ Title = "B", Build = function(tab)
	tab:Section({ Title = "B" }):Toggle({ Title = "Farm", Flag = "Farm", Callback = function(on)
		table.insert(farmed, on)
	end })
end })
local loaded = resumed:LoadAutoload()
Stub.check(loaded == true and resumed.Flags.Farm == nil, "autoload is accepted before the tab exists")
Stub.advance(1)
Stub.advance(1)
Stub.equal(resumed.Flags.Farm and resumed.Flags.Farm:Get(), true, "and applies once it is built")
Stub.equal(farmed[#farmed], true, "running the feature that was left on")

-- A condition on a row from a tab that isn't built yet still resolves.
local linked = newHub("LinkCheck")
local follower
linked:Tab({ Title = "A", Build = function(tab)
	follower = tab:Section({ Title = "A" }):Toggle({ Title = "Follower", ShowWhen = "Leader" })
end })
linked:Tab({ Title = "B", Build = function(tab)
	tab:Section({ Title = "B" }):Toggle({ Title = "Leader", Flag = "Leader", Default = false })
end })
Stub.advance(1)
Stub.equal(follower.Frame.Visible, false, "ShowWhen follows a row built later")
linked.Flags.Leader:Set(true)
Stub.flush()
Stub.equal(follower.Frame.Visible, true, "and keeps following it")

-- One tab failing does not stop the others.
local broken = newHub("BrokenCheck")
local survived
broken:Tab({ Title = "Fine", Build = function() end })
local bad = broken:Tab({ Title = "Bad", Build = function()
	error("no such remote")
end })
broken:Tab({ Title = "After", Build = function(tab)
	survived = tab:Section({ Title = "S" }):Toggle({ Title = "Still here" })
end })
Stub.advance(1)
Stub.check(survived ~= nil, "later tabs still build")
Stub.check(#broken.Errors == 1 and string.find(broken.Errors[1].Message or "", "no such remote", 1, true) ~= nil, "the failure is listed with its reason")
Stub.check(textOn(bad.page, "no such remote"), "and shown on the tab")

-- Unloading with tabs still queued leaves nothing running.
local gone = newHub("GoneCheck")
gone.builder.budget = 0
local touched = false
gone:Tab({ Title = "A", Build = function() end })
gone:Tab({ Title = "B", Build = function(tab)
	tab:Section({ Title = "B" }):Toggle({ Title = "One" })
	touched = true
end })
gone:Unload()
Stub.advance(1)
Stub.check(not touched, "nothing builds after unload")

-- One hub, many games: PlaceId, then GameId, then Default.
local games = newHub("GamesCheck")
local seen = {}
local function mark(name)
	return function(given)
		table.insert(seen, name)
		Stub.check(given == games, `{name} receives the window`)
	end
end
Stub.equal(games:LoadGame({ [1] = mark("place"), [77] = mark("universe"), Default = mark("default") }), true, "a matching module runs")
games:LoadGame({ [77] = mark("universe"), Default = mark("default") })
games:LoadGame({ [999] = mark("other"), Default = mark("default") })
Stub.equal(table.concat(seen, ","), "place,universe,default", "PlaceId wins, then GameId, then Default")
Stub.equal(games:LoadGame({ [999] = mark("other") }), false, "an unknown game with no Default reports false")

local requests = {}
Stub.request = function(options)
	table.insert(requests, options.Url)
	if string.find(options.Url, "good", 1, true) then
		return { StatusCode = 200, Body = "return function(window) window.remoteRan = true end" }
	elseif string.find(options.Url, "plain", 1, true) then
		return { StatusCode = 200, Body = "return 5" }
	elseif string.find(options.Url, "broken", 1, true) then
		return { StatusCode = 200, Body = "return function() error('bad module') end" }
	end
	return { StatusCode = 404, Body = "return function(window) window.remoteRan = 'never' end" }
end
local refused = games:LoadGame({ [1] = "http://example.com/good.luau" })
Stub.check(refused == false and #requests == 0, "a plain http address is refused without being fetched")
Stub.equal(games:LoadGame({ [1] = "https://example.com/missing.luau" }), false, "a failed download runs nothing")
Stub.equal(games.remoteRan, nil, "even when the error page is code")
Stub.equal(games:LoadGame({ [1] = "https://example.com/good.luau" }), true, "a good download runs")
Stub.equal(games.remoteRan, true, "with the window")
Stub.equal(games:LoadGame({ [1] = "https://example.com/plain.luau" }), false, "a file that returns no function is refused")
local before = #games.Errors
Stub.equal(games:LoadGame({ [1] = "https://example.com/broken.luau" }), false, "a module that errors reports false")
Stub.check(#games.Errors == before + 1, "and is listed in the errors")

window:Unload()
slow:Unload()
resumed:Unload()
linked:Unload()
broken:Unload()
games:Unload()
Stub.advance(1)
