-- The Home tab: who is playing, which game, quick actions and live figures.
-- Window:Home(options) builds it once; Schema.home lists the switches.

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")

local Create = require("../Core/Create")
local DiscordButton = require("./DiscordButton")
local Env = require("../Core/Env")
local Profile = require("./Profile")
local Row = require("../Elements/Row")
local Strings = require("../Core/Strings")

local SERVER_LIST = "https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100"
local REFRESH_SECONDS = 1

local Home = {}

local function dateLine(settings)
	local parts = {}
	local ok, weekday = pcall(os.date, "%A")
	local dated, date = pcall(os.date, settings.DateFormat)
	if ok and dated then
		table.insert(parts, `{weekday} {date}`)
	end
	if settings.ShowClock then
		local timed, clock = pcall(os.date, settings.ClockFormat)
		if timed then
			table.insert(parts, clock)
		end
	end
	return table.concat(parts, " · ")
end

local function keyLine(window)
	local tier = window:GetTier()
	-- Keyless is a window with no key system; NoKey is a tier that asks for none.
	if window.access.Keyless or window.access.NoKey then
		return tier
	end
	local left = window:GetKeyExpiry()
	if left then
		return Strings.get("{tier} key, {time} left", { tier = tier, time = Env.duration(left) })
	end
	return Strings.get("{tier} key", { tier = tier })
end

local function identity(window, section)
	local row = Row.new(section, {}, { bare = true })
	local strip = Create.new("Frame", {
		Name = "Identity",
		Size = UDim2.new(1, 0, 0, 60),
		Parent = row.content,
	})
	Create.list(strip, "Horizontal", 14, { VerticalAlignment = Enum.VerticalAlignment.Center })
	local holder = Create.new("Frame", { Name = "AvatarRing", Size = UDim2.fromOffset(56, 56), Parent = strip })
	local words = Create.new("Frame", { Name = "Words", Size = UDim2.new(0, 0, 1, 0), LayoutOrder = 1, Parent = strip }, {
		Create.new("UIFlexItem", { FlexMode = Enum.UIFlexMode.Fill }),
	})
	Create.list(words, "Vertical", 2, { VerticalAlignment = Enum.VerticalAlignment.Center })
	local function line(order, size, weight, role)
		return Create.new("TextLabel", {
			Size = UDim2.new(1, 0, 0, size + 4),
			TextSize = size,
			Weight = weight,
			TextTruncate = Enum.TextTruncate.AtEnd,
			LayoutOrder = order,
			Theme = { TextColor3 = role },
			Parent = words,
		})
	end
	local greeting = line(1, 18, "bold", "text")
	local who = line(2, 13, "regular", "textMuted")
	local when = line(3, 13, "regular", "textMuted")

	-- One stroke on a circle. An arc is drawn in halves, and their joins show.
	Create.corner(-1, holder)
	Create.new("UIStroke", { Thickness = 2, Theme = { Color = "accent" }, Parent = holder })
	local face, faceScope
	local view = {}

	function view.refresh()
		local settings = window.profile
		local _, username = Profile.names(settings)
		who.Text = if settings.Anonymous or not settings.ShowUsername then keyLine(window) else `{username} · {keyLine(window)}`
		when.Text = dateLine(settings)
	end

	-- Redraws the parts that anonymous mode and SetProfile change.
	function view.redraw()
		local settings = window.profile
		local name = Profile.names(settings)
		greeting.Text = if settings.Anonymous then Strings.get("Welcome") else Strings.get("Welcome, {name}", { name = name })
		if faceScope then
			row.scope:release(faceScope)
		end
		faceScope = row.scope:child()
		local picture = table.clone(settings)
		if picture.Avatar ~= "None" then
			picture.Avatar = "Viewport"
		end
		face = Profile.avatar(window, faceScope, holder, 46, picture)
		face.AnchorPoint = Vector2.new(0.5, 0.5)
		face.Position = UDim2.fromScale(0.5, 0.5)
		faceScope:add(face)
		view.refresh()
	end

	view.redraw()
	row.scope:connect(Players.LocalPlayer.CharacterAdded, function()
		task.delay(1, function()
			if not row.scope.cleaned then
				view.redraw()
			end
		end)
	end)
	return view
end

local function gameRow(window, section)
	local universe = game.GameId
	local card = section:Paragraph({
		Title = Strings.get("Place {id}", { id = game.PlaceId }),
		Content = "",
		Image = if universe and universe > 0 then `rbxthumb://type=GameIcon&id={universe}&w=150&h=150` else "gamepad-2",
		ImageSize = 40,
	})
	task.spawn(function()
		local ok, product = pcall(MarketplaceService.GetProductInfoAsync, MarketplaceService, game.PlaceId)
		if ok and type(product) == "table" and type(product.Name) == "string" and not card.scope.cleaned then
			card:SetTitle(product.Name)
		end
	end)
	return card
end

local function problem(window, title, reason)
	window:Notify({ Title = title, Content = tostring(reason), Kind = "danger" })
end

-- TeleportToPlaceInstance is marked deprecated, but its replacement,
-- TeleportAsync, only runs on the server. A client script has no other way.
local function rejoin(window)
	local ok, reason = pcall(function()
		-- Alone, the server closes as you leave, so there is nothing to return to.
		if #Players:GetPlayers() <= 1 or game.JobId == "" then
			TeleportService:Teleport(game.PlaceId, Players.LocalPlayer)
		else
			TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, Players.LocalPlayer)
		end
	end)
	if not ok then
		problem(window, Strings.get("Couldn't rejoin"), reason)
	end
end

local function hop(window)
	local ok, body = Env.http({ Url = string.format(SERVER_LIST, game.PlaceId) })
	if not ok then
		problem(window, Strings.get("Couldn't hop servers"), body)
		return
	end
	local decoded, list = Env.decode(body)
	local open = {}
	if decoded and type(list) == "table" and type(list.data) == "table" then
		for _, server in list.data do
			if type(server) == "table" and type(server.id) == "string" and server.id ~= game.JobId and (tonumber(server.playing) or 0) < (tonumber(server.maxPlayers) or 0) then
				table.insert(open, server.id)
			end
		end
	end
	if #open == 0 then
		problem(window, Strings.get("Couldn't hop servers"), Strings.get("No other server has room"))
		return
	end
	local moved, reason = pcall(TeleportService.TeleportToPlaceInstance, TeleportService, game.PlaceId, open[math.random(#open)], Players.LocalPlayer)
	if not moved then
		problem(window, Strings.get("Couldn't hop servers"), reason)
	end
end

local function copyJoin(window)
	local code = `game:GetService("TeleportService"):TeleportToPlaceInstance({game.PlaceId}, "{game.JobId}", game:GetService("Players").LocalPlayer)`
	if Env.copy(code) then
		window:Notify({ Title = Strings.get("Join code copied"), Kind = "success" })
	else
		problem(window, Strings.get("Couldn't copy"), Strings.get("This executor has no clipboard"))
	end
end

local function actions(window, section, options)
	local buttons = {}
	if options.Rejoin ~= false then
		table.insert(buttons, { Title = Strings.get("Rejoin"), Icon = "refresh-cw", Variant = "Outline", Confirm = true, Callback = function()
			rejoin(window)
		end })
	end
	if options.ServerHop ~= false then
		table.insert(buttons, { Title = Strings.get("Server hop"), Icon = "users", Variant = "Outline", Confirm = true, Callback = function()
			hop(window)
		end })
	end
	if options.CopyJoin ~= false and Env.setclipboard then
		table.insert(buttons, { Title = Strings.get("Copy join"), Icon = "copy", Variant = "Outline", Callback = function()
			copyJoin(window)
		end })
	end
	if #buttons == 0 then
		return
	end
	section:Buttons({ Buttons = buttons, Equal = true })
	section.scope:connect(TeleportService.TeleportInitFailed, function(player, _, message)
		if player == Players.LocalPlayer then
			problem(window, Strings.get("Couldn't teleport"), message)
		end
	end)
end

-- What's new and Discord, added once the update log (built a moment after the
-- window) is there to read. They share a line, as wide as each other.
local function links(window, section, options)
	local buttons = {}
	local log = window.updateLog
	local newest = log and log.updates[1]
	if options.Updates ~= false and newest and newest.Version then
		table.insert(buttons, { Title = Strings.get("What's new in {version}", { version = newest.Version }), Icon = "sparkles", Variant = "Outline", Callback = function()
			window:SelectTab(log.tab)
		end })
	end
	local invite = DiscordButton.settings(options.Discord)
	if invite then
		table.insert(buttons, { Title = invite.Label or Strings.get("Join the Discord"), Icon = invite.Icon or DiscordButton.LOGO, Color = DiscordButton.COLOR, Callback = function()
			DiscordButton.notify(window, DiscordButton.open(invite.Link), invite.Link)
		end })
	end
	if #buttons > 0 then
		section:Buttons({ Buttons = buttons, Equal = true })
	end
end

local function playerLine()
	return Strings.get("{count}/{max} players", { count = #Players:GetPlayers(), max = Players.MaxPlayers })
end

function Home.build(window, options)
	local tab = window:Tab({ Title = options.Title or Strings.get("Home"), Icon = options.Icon or "house" })
	table.remove(window.tabs, table.find(window.tabs, tab))
	table.insert(window.tabs, 1, tab)
	window:buildNav()
	window:SelectTab(tab)

	-- One flat section with hairlines between its parts: no card in a card.
	local section = tab:Section({ Style = "Flat" })
	local who = if options.Identity ~= false then identity(window, section) else nil
	if who and options.Game ~= false then
		section:Divider()
	end
	local card = if options.Game ~= false then gameRow(window, section) else nil
	if card and options.Server ~= false then
		card:Set(playerLine())
	end
	actions(window, section, options)
	local figures
	if options.Performance ~= false then
		section:Divider()
		figures = section:Stats({
			Style = "Plain",
			Columns = 3,
			Items = {
				{ Title = "FPS", Value = "-", Key = "fps" },
				{ Title = "Ping", Value = "-", Unit = "ms", Key = "ping" },
				{ Title = Strings.get("Session"), Value = "-", Key = "session" },
			},
		})
	end
	task.defer(function()
		if not section.scope.cleaned then
			links(window, section, options)
		end
	end)

	local frames, since = 0, os.clock()
	if figures then
		section.scope:connect(RunService.Heartbeat, function()
			frames += 1
		end)
	end
	local function refresh()
		if who then
			who.refresh()
		end
		if card and options.Server ~= false then
			card:Set(playerLine())
		end
		if figures then
			local now = os.clock()
			figures:Set("fps", math.floor(frames / math.max(now - since, 0.001) + 0.5))
			frames, since = 0, now
			local ok, ping = pcall(Players.LocalPlayer.GetNetworkPing, Players.LocalPlayer)
			figures:Set("ping", if ok then math.floor(ping * 1000 + 0.5) else "-")
			figures:Set("session", Env.duration(workspace.DistributedGameTime))
		end
	end
	task.spawn(function()
		while not section.scope.cleaned do
			task.wait(REFRESH_SECONDS)
			-- Nothing to draw while the hub is hidden or another tab is open.
			if not section.scope.cleaned and window.Visible and window.selected == tab then
				refresh()
			end
		end
	end)

	window.home = {
		tab = tab,
		figures = figures,
		redraw = function()
			if who then
				who.redraw()
			end
		end,
	}
	return tab
end

return Home
