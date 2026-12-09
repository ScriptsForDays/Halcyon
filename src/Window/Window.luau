-- The window: how one is made, laid out and given its tabs. The rest of its
-- methods are in the files beside this one, by job: Topbar, Navigation,
-- Search, Surface, Visibility, Frame, Tiers, Configs, Preferences and
-- Lifecycle. Everything a window creates is owned by its scope, so Unload is
-- one clean().

local UserInputService = game:GetService("UserInputService")

local Builder = require("../Features/Builder")
local CommandPalette = require("../Overlays/CommandPalette")
local Compat = require("../Elements/Compat")
local Config = require("../Features/Config")
local ConfigSection = require("../Features/ConfigSection")
local Create = require("../Core/Create")
local Dialog = require("../Overlays/Dialog")
local Drag = require("../Core/Drag")
local Env = require("../Core/Env")
local Favourites = require("../Features/Favourites")
local Hairline = require("../Core/Hairline")
local Header = require("./Header")
local Home = require("../Features/Home")
local Hud = require("../Features/Hud")
local Keybind = require("../Elements/Keybind")
local Layout = require("./Layout")
local Motion = require("../Core/Motion")
local Mount = require("../Core/Mount")
local Notifications = require("../Overlays/Notifications")
local Panels = require("../Overlays/Panels")
local Personalise = require("../Features/Personalise")
local Popup = require("../Overlays/Popup")
local Profile = require("../Features/Profile")
local QuickBar = require("../Features/QuickBar")
local Registry = require("../Elements/Registry")
local Schema = require("../Core/Schema")
local Services = require("../Features/Services")
local SettingsTab = require("../Features/SettingsTab")
local Sheet = require("../Containers/Sheet")
local Signal = require("../Core/Signal")
local Strings = require("../Core/Strings")
local Styles = require("../Core/Styles")
local Switches = require("./Switches")
local Tab = require("../Containers/Tab")
local TabOrder = require("./TabOrder")
local Theme = require("../Core/Theme")
local Translate = require("../Core/Translate")
local UpdateLog = require("../Features/UpdateLog")

local LANES, STRIPS, MINIMIZE = Layout.LANES, Layout.STRIPS, Layout.MINIMIZE

-- Below this window width the side navigation becomes a strip of tabs.
local NARROW = 560
-- Two columns of sections need at least this much page width.
local COLUMNS = 520
local DEFAULT_SIZE = Vector2.new(740, 500)

-- How a newly opened tab's page arrives (kind "PageTransition").
Styles.register("PageTransition", "Rise", { offset = Vector2.new(0, 8) })
Styles.register("PageTransition", "Slide", { offset = Vector2.new(16, 0) })
Styles.register("PageTransition", "None", {})

local Window = {}
Window.__index = Window

-- The rest of a window's methods, by job.
for _, part in {
	require("./Search"),
	require("./Tiers"),
	require("./Configs"),
	require("./Lifecycle"),
	require("./Surface"),
	require("./Visibility"),
	require("./Topbar"),
	require("./Navigation"),
	require("./Frame"),
	require("./Preferences"),
} do
	for name, method in part do
		Window[name] = method
	end
end

function Window.new(library, options, access)
	-- A copy with the plainer switch names filled in; the hub's table is left alone.
	options = Switches.normalize(options)
	local self = setmetatable({}, Window)
	self.library, self.options = library, options
	self.scope = library.scope:child()
	self.folder = Env.safeName(options.Folder or options.Title) or "Default"
	self.config = Config.new(self.folder, Config.gameKey(options.Configs))
	-- Callback failures, newest last; see Window:recordError.
	self.Errors, self.ErrorsChanged = {}, Signal.new()
	self.builder = Builder.new(self)
	self.showErrors = options.ShowErrors ~= false
	self.preferencesPath = `Halcyon/{self.folder}/settings.json`
	self.Flags, self.tabs, self.keybinds, self.gated = {}, {}, {}, {}
	-- Pages made with Tab:Page; they search like tabs but stay out of the
	-- navigation, which marks the tab they belong to instead.
	self.subPages = {}
	-- Fires (section, open) when a section moves into its own panel or back.
	self.SectionPopped = Signal.new()
	-- Fires (latest, notes) when UpdateCheck finds a newer version.
	self.UpdateAvailable = Signal.new()
	self.OnUnload, self.KeybindsChanged, self.TabChanged, self.Tick = Signal.new(), Signal.new(), Signal.new(), Signal.new()
	-- Fires (action, name) after a config is saved, loaded, deleted or set to autoload.
	self.ConfigChanged = Signal.new()
	self.query = ""
	self.Visible = true
	self.Title, self.Subtitle, self.Icon = options.Title or "Halcyon", options.Subtitle, options.Icon
	-- The default look for each kind of control, from Styles and the older
	-- single options; an element's own Style wins over it.
	self.styles = Styles.defaults(options)
	-- The header look decides the top bar's height (see Header.luau).
	self.header = Styles.pick("Header", nil, self)
	self.topbarHeight = self.header.height or 48
	self.sectionStyle = options.SectionStyle
	-- The value bubble over a slider's knob while it is dragged.
	self.sliderTooltips = options.SliderTooltips ~= false
	self.sliderTooltipStyle = options.SliderTooltipStyle or "Rounded"
	-- The ring drawn around a toggle's switch while its row is hovered. With
	-- no colour given it uses the theme's accent.
	self.toggleOutline = options.ToggleOutline ~= false
	self.toggleOutlineColor = options.ToggleOutlineColor
	-- The light that crosses locked rows and sections every few seconds.
	self.lockShimmer = options.LockShimmer ~= false
	-- The finish on filled, outline and danger buttons: "Sweep", "Ripple",
	-- "Lift", "Glow" or "None".
	self.buttonEffect = options.ButtonEffect or "Sweep"

	if not access and type(options.Tiers) == "table" then
		local rank = table.find(options.Tiers, options.Tier) or 1
		access = {
			Tiers = table.clone(options.Tiers),
			Tier = options.Tiers[rank],
			Rank = rank,
			PaidRank = table.find(options.Tiers, options.PaidTier or "Paid"),
		}
	elseif not access then
		-- No key system: the window is Keyless, which ranks below every tier.
		access = { Tiers = {}, Tier = "Keyless", Rank = 0, Keyless = true }
	end
	self.access = access
	-- The wording on a locked row's badge. "{tier}" becomes the tier's name.
	self.lockText = options.LockText or Strings.get("Requires {tier}")
	self.paidLockText = options.PaidLockText or Strings.get("Paid only")
	-- The second line on a locked section's overlay.
	self.lockHint = options.LockHint
	self.paidLockHint = options.PaidLockHint or Strings.get("Unlock with a paid key")
	self.lockedSections = {}

	-- Saved preferences win over the script's defaults: they are the player's choice.
	local saved = if options.SavePreferences == false then {} else Window.readSaved(self.preferencesPath)
	-- Only a language the player picked is saved; the hub's own choice is
	-- applied again on every run.
	self.languagePicked = if type(saved.language) == "string" then saved.language else nil
	-- Popped-out panels by section: where they sit and whether they were out.
	self.popOutState = if type(saved.popOuts) == "table" then saved.popOuts else {}
	-- The player's own look: themes they made, then what applies at build
	-- time; the rest is restored once the window exists.
	self.personal, self.customThemes = {}, {}
	Personalise.loadThemes(self, saved.themes)
	Personalise.restore(self, saved.personal, true)
	local function style(name)
		return if LANES[name] or STRIPS[name] then name else nil
	end
	self.tabStyle = style(saved.tabStyle) or style(self.styles.Navigation) or "Sidebar"
	self.scale = math.clamp(tonumber(saved.scale) or tonumber(options.Scale) or 1, 0.75, 1.25)
	self.toggleKey = Keybind.keyFromName(saved.toggleKey) or options.ToggleKey or Enum.KeyCode.RightShift
	self.minimizeStyle = if MINIMIZE[saved.minimizeStyle] then saved.minimizeStyle elseif MINIMIZE[self.styles.Minimize] then self.styles.Minimize else "Topbar"
	self.collapsedGroups = {}
	for _, name in if type(saved.collapsedGroups) == "table" then saved.collapsedGroups else options.CollapsedGroups or {} do
		if type(name) == "string" then
			self.collapsedGroups[name] = true
		end
	end
	self.profile = Profile.settings(options.Profile)
	if type(saved.anonymous) == "boolean" then
		self.profile.Anonymous = saved.anonymous
	end
	-- The player's own look: restored early for what applies at build time,
	-- and again once the window exists.
	-- The newest update-log release the player has opened.
	self.updateSeen = if type(saved.updateSeen) == "string" then saved.updateSeen else nil
	-- The last version whose "What's new" card the player saw.
	self.changelogSeen = if type(saved.changelog) == "string" then saved.changelog else nil
	-- Spotlights the player already dismissed.
	self.seenSpotlights = {}
	for _, id in if type(saved.seen) == "table" then saved.seen else {} do
		if type(id) == "string" then
			self.seenSpotlights[id] = true
		end
	end
	-- Only a choice the player made counts. Files written before 2.5 held
	-- reducedMotion = false for everyone, so from those only true is a choice.
	if saved.motion == "reduced" or saved.reducedMotion == true then
		Motion.setPlayerChoice(true)
	elseif saved.motion == "full" then
		Motion.setPlayerChoice(false)
	else
		Motion.setPlayerChoice(nil)
	end
	if type(options.Theme) == "table" then
		local added, message = Theme.add(options.Theme)
		if added then
			Theme.set(options.Theme.Name)
		else
			warn("[Halcyon] " .. message)
		end
	elseif options.Theme then
		Theme.set(options.Theme)
	end
	if type(saved.theme) == "string" then
		Theme.set(saved.theme)
	end

	local size = options.Size
	self.size = if typeof(size) == "Vector2" then size elseif typeof(size) == "UDim2" then Vector2.new(size.X.Offset, size.Y.Offset) else DEFAULT_SIZE
	-- Where the player last left the window and how big they made it.
	local function point(value)
		return if type(value) == "table" and type(value.x) == "number" and type(value.y) == "number" then Vector2.new(value.x, value.y) else nil
	end
	self.size = point(saved.size) or self.size
	self.placed = point(saved.position)
	library.scale = self.scale
	Hairline.setScale(self.scale)

	self.gui = Create.new("ScreenGui", { Name = "Halcyon", DisplayOrder = library.displayOrder, Parent = Mount.parent() })
	self.scope:add(self.gui)
	Translate.watch(self.gui)
	-- Active, so a press on the window never reaches the game underneath.
	self.root = Create.centred(Create.new("Frame", {
		Name = "Window",
		Active = true,
		ClipsDescendants = true,
		Theme = { BackgroundColor3 = "background" },
		Parent = self.gui,
	}))
	Create.corner(12, self.root)
	Create.stroke("stroke", self.root)
	self.uiScale = Create.new("UIScale", { Scale = self.scale, Parent = self.root })
	-- layout() already fits the window to the screen; this floor and ceiling
	-- hold even when something sets its size directly.
	Create.new("UISizeConstraint", { MinSize = Vector2.new(240, 48), MaxSize = Vector2.new(1600, 1000), Parent = self.root })
	if options.Shadow ~= false then
		self:buildShadow()
	end
	self:buildSurface()

	self:buildTopbar()
	self.body = Create.new("Frame", {
		Name = "Body",
		Position = UDim2.fromOffset(0, self.topbarHeight),
		Size = UDim2.new(1, 0, 1, -self.topbarHeight),
		ClipsDescendants = true,
		Parent = self.root,
	})
	self.pages = Create.new("Frame", { Name = "Pages", Parent = self.body })
	self.empty = Create.centred(Create.new("TextLabel", {
		Name = "Empty",
		Text = "",
		Size = UDim2.new(1, -32, 0, 40),
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Center,
		Visible = false,
		Theme = { TextColor3 = "textMuted" },
		Parent = self.pages,
	}))

	self.openButton = Create.new("TextButton", {
		Name = "Open",
		Text = "",
		Size = UDim2.fromOffset(48, 48),
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 10),
		Visible = false,
		Theme = { BackgroundColor3 = "surface" },
		Parent = self.gui,
	})
	Create.corner(-1, self.openButton)
	Create.stroke("stroke", self.openButton)
	Create.centred(Create.icon(self.Icon or "menu", 22, "accent", self.openButton))
	Drag.move(self.scope, self.openButton, self.openButton, {
		onTap = function()
			self:restore()
		end,
	})

	self.pill = Create.new("TextButton", {
		Name = "Pill",
		Text = "",
		Size = UDim2.fromOffset(0, 44),
		AutomaticSize = Enum.AutomaticSize.X,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 10),
		Visible = false,
		Theme = { BackgroundColor3 = "surface" },
		Parent = self.gui,
	})
	Create.corner(-1, self.pill)
	Create.stroke("stroke", self.pill)
	Create.padding(self.pill, 16, 0)
	Create.list(self.pill, "Horizontal", 8)
	Create.icon(self.Icon or "menu", 16, "accent", self.pill)
	self.pillLabel = Create.new("TextLabel", {
		Name = "Title",
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = self.Title,
		TextSize = 13,
		Weight = "bold",
		LayoutOrder = 1,
		Theme = { TextColor3 = "text" },
		Parent = self.pill,
	})
	Create.icon("maximize-2", 14, "textMuted", self.pill).LayoutOrder = 2
	Drag.move(self.scope, self.pill, self.pill, {
		onTap = function()
			self:restore()
		end,
	})

	if not library.touch and options.Resizable ~= false then
		self:buildGrip()
	end

	self.scope:connect(UserInputService.InputBegan, function(input, processed)
		if not processed and not library.listeningForKey and self.toggleKey and input.KeyCode == self.toggleKey then
			self:menuKey()
		end
	end)
	self.scope:connect(self.gui:GetPropertyChangedSignal("AbsoluteSize"), function()
		self:layout()
	end)
	self.scope:add(Theme.Changed:Connect(function()
		self:savePreferences()
	end))

	if options.CommandPalette then
		self.paletteBound = true
		CommandPalette.bind(self)
	end
	Personalise.restore(self, saved.personal, false)
	-- The update log is built once the hub's own tabs exist, so it comes
	-- after them in the navigation.
	local updates = Schema.settings(options.UpdateLog)
	if updates then
		self.pendingUpdates = {}
		task.defer(function()
			if self.scope.cleaned then
				return
			end
			local log = UpdateLog.build(self, updates)
			for _, update in self.pendingUpdates do
				log.add(update)
			end
			self.pendingUpdates = nil
		end)
	end
	if options.FocusRing ~= false then
		self:buildFocusRing()
	end
	Switches.build(self)
	if options.TabReorder then
		TabOrder.setup(self, saved.tabOrder)
	end
	Services.watchUpdates(self, options.UpdateCheck)
	self:layout()
	-- After the first layout, which picks the navigation the tab goes in.
	if options.Favourites then
		Favourites.setup(self, saved.favourites)
	end
	self:pop(true)
	return self
end

-- Turns one of the window's switches on or off while the hub runs:
-- Window:Set("Search", false), Window:Set("Watermark", { Fields = {...} }).
-- Returns false for a name it doesn't know.
function Window:Set(name, value)
	return Switches.set(self, name, value)
end

-- The current state of a switch, or nil for a name it doesn't know.
function Window:Get(name)
	return Switches.get(self, name)
end

-- The player's own look, changed live and saved: "Font", "TextSize",
-- "Radius", "Density", "Transparency", "NoticePosition", "AccentGradient"
-- or "SafeStatus". Returns true when the value was accepted.
function Window:SetPersonal(key, value)
	return Personalise.set(self, key, value)
end

function Window:PersonaliseSection(tab, options)
	return Translate.quietly(Personalise.section, self, tab, options)
end

function Window:ThemeBuilder(tab, options)
	return Translate.quietly(Personalise.builder, self, tab, options)
end

-- A loading screen over the window that moves only when the hub reports
-- progress. Returns { SetProgress(fraction, text), Done() }.
function Window:Loading(options)
	return Panels.loading(self, options)
end

-- A "What's new" card shown once per version. See Panels.changelog.
function Window:Changelog(options)
	return Panels.changelog(self, options)
end

-- The built-in first tab: who is playing, which game, quick actions and live
-- figures. Returns an ordinary tab; asking again returns the same one.
function Window:Home(options)
	if self.home then
		return self.home.tab
	end
	options = options or {}
	Schema.check("Home", options, Schema.home)
	return Home.build(self, options)
end

function Window:About(tab, options)
	return Panels.about(self, tab, options)
end

function Window:SettingsTab(options)
	return Translate.quietly(SettingsTab.build, self, options)
end

-- The config block (name, save, load, delete, load on start) on any tab
-- or section.
function Window:ConfigSection(target, options)
	return Translate.quietly(ConfigSection.build, self, target, options)
end

-- A panel that slides over the page from the right; see Sheet.luau.
function Window:Sheet(options)
	return Sheet.new(self, options)
end

-- A floating bar of chosen toggles and buttons; see QuickBar.luau.
function Window:QuickBar(options)
	return QuickBar.new(self, options)
end

function Window:Watermark(options)
	return Hud.watermark(self, options)
end

function Window:KeybindList(options)
	return Hud.keybindList(self, options)
end

function Window:SetAccent(color)
	Theme.setAccent(color)
end

-- Adds a release to the update log: { Version, Date, Title, Summary,
-- Image, Pinned, Entries = { { Kind = "New" | "Improved" | "Fixed" |
-- "Removed" | "Security", Text } } }. Needs UpdateLog on the window.
function Window:AddUpdate(update)
	if self.updateLog then
		self.updateLog.add(update)
	elseif self.pendingUpdates then
		table.insert(self.pendingUpdates, update)
	else
		warn("[Halcyon] AddUpdate needs UpdateLog = true on CreateWindow.")
	end
end

-- Blocks the window with a message until Unlock.
function Window:Lock(options)
	return Panels.lock(self, options)
end

function Window:Unlock()
	return Panels.unlock(self)
end

-- Opens the search over every tab and row; see CommandPalette.luau.
function Window:OpenPalette()
	return CommandPalette.open(self)
end

-- Greys every control in the window at once, and turns them back on; rows
-- the hub disabled itself stay disabled.
function Window:SetEnabled(enabled)
	self.disabledAll = enabled == false
	local places = table.clone(self.tabs)
	for _, page in self.subPages do
		table.insert(places, page)
	end
	for _, tab in places do
		for _, entry in tab.entries do
			if entry.handle.SetBlocked then
				entry.handle:SetBlocked(Registry.blocked(self, entry.section))
			end
		end
	end
end

-- Fits the window to the screen and picks the navigation and column layout
-- for the width it ended up with. Runs on every viewport or setting change.
function Window:layout()
	local view, scale = self.gui.AbsoluteSize, self.scale
	local width = math.floor(math.max(math.min(self.size.X, (view.X - 16) / scale), 240))
	local height = math.floor(math.max(math.min(self.size.Y, (view.Y - 16) / scale), 200))
	local folded = self.minimized and self:minimizeMode() == "Topbar"
	self.root.Size = UDim2.fromOffset(width, if folded then self.topbarHeight else height)
	self.body.Visible = not folded
	-- Folded to its top bar, the window's bottom edge is the seam's line; the
	-- seam would show past the rounded corners.
	self.topbarSeam.Visible = not folded and not self.sidebarHeader
	if self.grip then
		self.grip.Visible = not folded and self.options.Resizable ~= false
	end

	local narrow = width < NARROW
	local style = self.tabStyle
	if narrow and self:lane(style) then
		style = "Top"
	end
	if style ~= self.activeStyle then
		self.activeStyle = style
		self:buildNav()
	end
	self.narrowTopbar = narrow
	self:fitTopbarSearch()
	-- The dock fills the bottom strip, so the grip sits above it instead of
	-- over the last tab's label.
	if self.grip then
		self.grip.Position = UDim2.new(1, -2, 1, -2 - (if style == "Dock" then STRIPS.Dock else 0))
	end

	self.wide = self.options.Columns ~= 1 and width - (self:lane(style) or 0) >= COLUMNS
	for _, tab in self.tabs do
		tab:reflow(self.wide)
	end
	for _, page in self.subPages do
		page:reflow(self.wide)
	end

	-- The top-left corner sits on a whole pixel, wherever the window goes:
	-- centred at first, then where the player dragged it, kept on screen.
	local shown = Vector2.new(width * scale, height * scale)
	local corner = self.placed or (view - shown) / 2
	corner = Vector2.new(
		math.round(math.clamp(corner.X, 0, math.max(view.X - shown.X, 0))),
		math.round(math.clamp(corner.Y, 0, math.max(view.Y - shown.Y, 0)))
	)
	self.root.Position = UDim2.fromOffset(corner.X + shown.X / 2, corner.Y + shown.Y / 2)
end

function Window:Tab(options)
	if type(options) == "string" then
		options = { Title = options }
	end
	if type(options) ~= "table" or type(options.Title) ~= "string" then
		error("Tab needs a Title", 2)
	end
	Schema.check(`Tab "{options.Title}"`, options, Schema.tab)
	local tab = Tab.new(self, options)
	table.insert(self.tabs, tab)
	tab:reflow(self.wide)
	self:buildNav()
	-- The Favourites tab leads the list, but a hub opens on its own first tab.
	if not tab.Hidden and not self.makingFavourites and (not self.selected or self.selected.Hidden) then
		self:SelectTab(tab)
	end
	-- ShowWhen given when the tab is made; Visible was read by Tab.new.
	if options.ShowWhen ~= nil then
		local source, expected = Registry.condition(options.ShowWhen)
		Registry.follow(tab, source, expected, true)
	end
	if type(options.Build) == "function" then
		self.builder:add(tab, options.Build)
	end
	return tab
end

function Window:SelectTab(tab)
	if self.selected == tab or tab.Hidden then
		return
	end
	Popup.close(self.library)
	if self.selected then
		self.selected.page.Visible = false
	end
	self.selected = tab
	tab.page.Visible = true
	local arrive = Styles.pick("PageTransition", nil, self)
	if arrive.offset and not Motion.reduced then
		tab.page.Position = UDim2.fromOffset(arrive.offset.X, arrive.offset.Y)
		Motion.tween(tab.page, "base", { Position = UDim2.fromOffset(0, 0) })
	else
		tab.page.Position = UDim2.fromOffset(0, 0)
	end
	self:paintTabs()
	self.TabChanged:Fire(tab)
	self.builder:open(tab)
end

function Window:checkFlag(flag)
	if flag == nil then
		return nil
	elseif type(flag) ~= "string" or flag == "" then
		return "A Flag must be a non-empty string"
	end
	local owner = self.Flags[flag]
	return if owner then `Flag "{flag}" is already used by "{owner.Title or flag}"` else nil
end

function Window:claimFlag(flag, handle, scope)
	if flag == nil then
		return
	end
	handle.Flag = flag
	self.Flags[flag] = handle
	self.config.flags[flag] = handle
	local owner = scope or handle.scope
	owner:add(function()
		if self.Flags[flag] == handle then
			self.Flags[flag] = nil
			self.config.flags[flag] = nil
		end
	end)
end

-- Tiers ---------------------------------------------------------------------

-- Runs `callback` once a second while `scope` lives. One loop serves every
-- clock in the window, and it starts only when something asks for it.
function Window:everySecond(scope, callback)
	scope:add(self.Tick:Connect(callback))
	if not self.ticker then
		self.ticker = self.scope:add(task.spawn(function()
			while true do
				task.wait(1)
				self.Tick:Fire()
			end
		end))
	end
end

-- Feedback ------------------------------------------------------------------

function Window:Notify(options)
	return Notifications.push(self.library, options)
end

-- Dismisses every notice on screen or waiting.
function Window:ClearNotifications()
	Notifications.clear(self.library)
end

function Window:Dialog(options)
	return Dialog.open(self.library, options)
end

-- Configs -------------------------------------------------------------------

-- Switches the language for everything built from now on and remembers the
-- player's pick. Parts already on screen keep their text until the hub runs
-- again. Returns the code used.
function Window:SetLanguage(code)
	local chosen = Strings.setLanguage(code)
	self.languagePicked = chosen
	Translate.setLanguage(chosen)
	-- Written now rather than batched: the pick only matters on the next
	-- run, and the player may unload straight after making it.
	if self.options.SavePreferences ~= false and Env.canSave then
		self:writePreferences()
	end
	return chosen
end

-- Values ----------------------------------------------------------------------

local ERROR_HISTORY = 50

function Window:recordError(title, message, trace)
	local entry = { Title = title, Message = message, Trace = trace, Time = os.time() }
	table.insert(self.Errors, entry)
	if #self.Errors > ERROR_HISTORY then
		table.remove(self.Errors, 1)
	end
	self.ErrorsChanged:Fire(entry)
end

-- Asks the UpdateCheck address now. Returns ok, latest (nil when this is
-- the newest), notes.
function Window:CheckForUpdate()
	return Services.check(self)
end

-- A panel listing what this executor offers and what is locked for it.
function Window:SupportPanel()
	return Translate.quietly(Services.supportPanel, self)
end

-- A panel listing the callbacks that failed this session.
function Window:ErrorsPanel()
	return Translate.quietly(Services.errorsPanel, self)
end

function Window:ClearErrors()
	table.clear(self.Errors)
	self.ErrorsChanged:Fire(nil)
end

-- The executor functions in `names` this executor lacks; empty when it has them all.
function Window:Require(names)
	return Env.missing(names)
end

Compat.tabs(Window)

return Window
