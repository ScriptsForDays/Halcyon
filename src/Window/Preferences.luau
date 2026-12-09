-- What the player changed and Halcyon remembers: size, theme, scale, menu key
-- and the rest. Window.luau copies these methods onto every window.

local Env = require("../Core/Env")
local Favourites = require("../Features/Favourites")
local Hairline = require("../Core/Hairline")
local Motion = require("../Core/Motion")
local Popup = require("../Overlays/Popup")
local Strings = require("../Core/Strings")
local TabOrder = require("./TabOrder")
local Theme = require("../Core/Theme")

local Preferences = {}

local PREFERENCES_VERSION = 1

function Preferences.readSaved(path)
	local content = Env.read(path)
	if not content then
		return {}
	end
	local ok, saved = Env.decode(content)
	if not ok or type(saved) ~= "table" or saved.version ~= PREFERENCES_VERSION then
		return {}
	end
	return saved
end

function Preferences:SetScale(scale)
	self.scale = math.clamp(tonumber(scale) or 1, 0.75, 1.25)
	self.library.scale = self.scale
	self.uiScale.Scale = self.scale
	Hairline.setScale(self.scale)
	Popup.close(self.library)
	self:layout()
	self:savePreferences()
end

function Preferences:SetToggleKey(key)
	self.toggleKey = if typeof(key) == "EnumItem" then key else nil
	self:savePreferences()
end

function Preferences:SetAnonymous(anonymous)
	self.profile.Anonymous = anonymous == true
	self:buildNav()
	if self.home then
		self.home.redraw()
	end
	self:savePreferences()
end

-- Changes profile settings (Avatar, ShowClock, Name and the rest) after creation.
function Preferences:SetProfile(settings)
	for key, value in settings do
		self.profile[key] = value
	end
	self:buildNav()
	if self.home then
		self.home.redraw()
	end
end

-- Turns slider tooltips on or off for the whole window and, optionally,
-- picks their shape: "Rounded", "Sharp", "Pill" or "Plain".
function Preferences:SetSliderTooltips(enabled, style)
	self.sliderTooltips = enabled == true
	if style then
		self.sliderTooltipStyle = style
		self.styles.SliderTooltip = style
	end
end

-- Turns the toggle hover outline on or off for the whole window. `color` is
-- optional: a Color3 sets it, false goes back to the theme's accent.
function Preferences:SetToggleOutline(enabled, color)
	self.toggleOutline = enabled == true
	if color ~= nil then
		self.toggleOutlineColor = if typeof(color) == "Color3" then color else nil
	end
end

function Preferences:SetReducedMotion(reduced)
	Motion.setPlayerChoice(reduced == true)
	self:savePreferences()
end

function Preferences:writePreferences()
	self.preferencesQueued = false
	local collapsed = {}
	for name in self.collapsedGroups do
		table.insert(collapsed, name)
	end
	table.sort(collapsed)
	local seen = {}
	for id in self.seenSpotlights do
		table.insert(seen, id)
	end
	table.sort(seen)
	local themes = {}
	for _, plain in self.customThemes do
		table.insert(themes, plain)
	end
	local encoded, text = Env.encode({
		seen = seen,
		changelog = self.changelogSeen,
		updateSeen = self.updateSeen,
		personal = self.personal,
		themes = themes,
		version = PREFERENCES_VERSION,
		collapsedGroups = collapsed,
		minimizeStyle = self.minimizeStyle,
		size = { x = self.size.X, y = self.size.Y },
		position = if self.placed then { x = self.placed.X, y = self.placed.Y } else nil,
		theme = Theme.current.Name,
		tabStyle = self.tabStyle,
		scale = self.scale,
		motion = if Motion.playerChoice() == nil then nil elseif Motion.playerChoice() then "reduced" else "full",
		anonymous = self.profile.Anonymous,
		toggleKey = if self.toggleKey then self.toggleKey.Name else "",
		language = self.languagePicked,
		favourites = Favourites.saved(self),
		tabOrder = TabOrder.saved(self),
		popOuts = if next(self.popOutState) then self.popOutState else nil,
	})
	local wrote, message = false, Strings.get("The settings could not be encoded.")
	if encoded then
		wrote, message = Env.write(self.preferencesPath, text)
	end
	if not wrote and not self.preferencesWarned then
		self.preferencesWarned = true
		self:Notify({ Title = Strings.get("Settings not saved"), Content = message, Kind = "warning" })
	end
end

-- Interface choices are saved on their own, a moment after the last change.
-- Without file functions nothing is written; the Settings tab says so.
function Preferences:savePreferences()
	if self.options.SavePreferences == false or not Env.canSave or self.preferencesQueued then
		return
	end
	self.preferencesQueued = true
	task.delay(0.5, function()
		if not self.scope.cleaned and self.preferencesQueued then
			self:writePreferences()
		end
	end)
end

return Preferences
