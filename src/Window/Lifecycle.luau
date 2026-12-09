-- What runs once the hub is built, per-game modules, and unloading.
-- Window.luau copies these methods onto every window.

local Games = require("../Features/Games")
local Popup = require("../Overlays/Popup")
local Strings = require("../Core/Strings")

local Lifecycle = {}

-- Runs `callback` once every tab with Build has been built.
function Lifecycle:WhenBuilt(callback)
	self.builder:whenDone(callback)
end

-- Runs this game's module: { [PlaceId or GameId] = function(window) or an
-- https address, Default = ... }. Returns true, or false and the reason.
function Lifecycle:LoadGame(games)
	return Games.load(self, games)
end

-- What the Unload button does. With ConfirmUnload on (the default) the
-- player is asked first; a hub calling Unload() itself is never asked.
function Lifecycle:RequestUnload()
	if self.options.ConfirmUnload == false then
		self:Unload()
		return
	end
	self:Dialog({
		Title = Strings.get("Unload the hub?"),
		Content = Strings.get("Everything it turned on stops. Run the script again to bring it back."),
		Icon = "power",
		Dismissible = true,
		Buttons = {
			{ Title = Strings.get("Keep") },
			{
				Title = Strings.get("Unload"),
				Variant = "Danger",
				Callback = function()
					self:Unload()
				end,
			},
		},
	})
end

function Lifecycle:Unload()
	if self.unloaded then
		return
	end
	self.builder:stop()
	self.unloaded = true
	if self.preferencesQueued then
		self:writePreferences()
	end
	self.OnUnload:Fire()
	Popup.close(self.library)
	self.library.scope:release(self.scope)
	local index = table.find(self.library.windows, self)
	if index then
		table.remove(self.library.windows, index)
	end
	if self.onUnloaded then
		self.onUnloaded()
	end
end

return Lifecycle
