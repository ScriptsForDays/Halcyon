-- Saved configs, share codes, undo, and reading or writing every flagged
-- value at once. Window.luau copies these methods onto every window.

local Env = require("../Core/Env")
local Strings = require("../Core/Strings")

local Configs = {}

-- Runs a config call and announces it on ConfigChanged when it worked.
local function announce(window, action, name, ok, message)
	if ok then
		window.ConfigChanged:Fire(action, Env.safeName(name))
	end
	return ok, message
end

function Configs:SaveConfig(name)
	self.builder:finish()
	return announce(self, "save", name, self.config:save(name))
end

function Configs:LoadConfig(name)
	self.builder:finish()
	self:keepForUndo()
	return announce(self, "load", name, self.config:load(name))
end

-- Every flagged element's value, by flag.
function Configs:GetValues()
	self.builder:finish()
	local values = {}
	for flag, handle in self.Flags do
		if handle.Get then
			values[flag] = handle:Get()
		end
	end
	return values
end

-- Sets flags from a table of flag = value; flags the hub doesn't have are
-- skipped. With `silent`, callbacks don't run. Returns how many were set.
function Configs:SetValues(values, silent)
	self.builder:finish()
	self:keepForUndo()
	local count = 0
	for flag, value in values do
		local handle = self.Flags[flag]
		if handle and handle.Set then
			if silent and handle.SetSilent then
				handle:SetSilent(value)
			else
				handle:Set(value)
			end
			count += 1
		end
	end
	return count
end

-- Puts every flagged element back to the value it was made with.
function Configs:ResetValues()
	self.builder:finish()
	self:keepForUndo()
	for _, handle in self.Flags do
		if handle.Reset then
			handle:Reset()
		end
	end
end

-- Remembers the current values so the next Undo can bring them back. Only
-- the latest change is kept.
function Configs:keepForUndo()
	self.undoValues = self.config:collect()
end

-- Restores the values from before the last LoadConfig, ImportConfig,
-- SetValues or ResetValues. Returns false when there is nothing to undo.
function Configs:Undo()
	self.builder:finish()
	local values = self.undoValues
	if not values then
		return false, Strings.get("Nothing to undo.")
	end
	self.undoValues = nil
	local count = self.config:apply(values)
	return true, Strings.get("Restored {count} settings.", { count = count })
end

-- Share codes -------------------------------------------------------------------

local SHARE_PREFIX = "Halcyon1:"

-- The flagged values as one line of text players can paste to each other.
-- Needs no file functions.
function Configs:ExportConfig()
	self.builder:finish()
	local ok, text = Env.encode({ folder = self.folder, flags = self.config:collect() })
	return if ok then SHARE_PREFIX .. text else nil
end

-- Applies a code from ExportConfig. Returns ok, message.
function Configs:ImportConfig(code)
	self.builder:finish()
	if type(code) ~= "string" then
		return false, Strings.get("Paste a share code first.")
	end
	code = string.match(code, "^%s*(.-)%s*$")
	if string.sub(code, 1, #SHARE_PREFIX) ~= SHARE_PREFIX then
		return false, Strings.get("That isn't a Halcyon share code.")
	end
	local ok, decoded = Env.decode(string.sub(code, #SHARE_PREFIX + 1))
	if not ok or type(decoded) ~= "table" or type(decoded.flags) ~= "table" then
		return false, Strings.get("The share code is incomplete. Copy it again.")
	end
	self:keepForUndo()
	local count = self.config:apply(decoded.flags)
	self.ConfigChanged:Fire("import", nil)
	return true, Strings.get("Imported {count} settings.", { count = count })
end

-- Callback errors ------------------------------------------------------------------

function Configs:DeleteConfig(name)
	return announce(self, "delete", name, self.config:delete(name))
end

function Configs:ConfigExists(name)
	return self.config:exists(name)
end

function Configs:ListConfigs()
	return self.config:list()
end

function Configs:SetAutoload(name)
	return announce(self, "autoload", name, self.config:setAutoload(name))
end

function Configs:GetAutoload()
	return self.config:getAutoload()
end

-- Call this after every element exists: a flag the hub has not created yet
-- is skipped.
function Configs:LoadAutoload()
	local name = self.config:getAutoload()
	if not name then
		return false, Strings.get("No autoload config is set.")
	end
	-- Rows still being built would miss their saved values; wait for them.
	if self.builder:busy() then
		self.builder:whenDone(function()
			self.config:load(name)
		end)
		return true, Strings.get("Autoload will load when the tabs are ready")
	end
	return self.config:load(name)
end

return Configs
