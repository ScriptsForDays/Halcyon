-- Showing, hiding and minimising the window, and the motion of each.
-- Window.luau copies these methods onto every window.

local RunService = game:GetService("RunService")

local Icons = require("../Core/Icons")
local Layout = require("./Layout")
local Motion = require("../Core/Motion")
local Popup = require("../Overlays/Popup")
local Strings = require("../Core/Strings")
local Styles = require("../Core/Styles")
local Switches = require("./Switches")

local MINIMIZE = Layout.MINIMIZE

local Visibility = {}

-- How the window appears and leaves (kind "Open"): scale grows from this
-- size, offset slides from this many pixels away, unroll opens down from
-- the top bar. Rise is the default because it only moves the window: a
-- scaling open redraws every label at each step, so text looks like it
-- starts small and grows.
Styles.register("Open", "Rise", { offset = Vector2.new(0, 14) })
Styles.register("Open", "Pop", { scale = 0.96 })
Styles.register("Open", "Zoom", { scale = 0.86, timing = "spring" })
Styles.register("Open", "Drop", { offset = Vector2.new(0, -18) })
Styles.register("Open", "Slide", { offset = Vector2.new(-28, 0) })
Styles.register("Open", "Unroll", { unroll = true })
Styles.register("Open", "None", {})

-- The window grows, slides or unrolls into place as it appears, in the
-- window's Open look. A newer show or hide cancels an older one's ending.
-- `firstOpen` is set when the window has just been made: the hub builds its
-- tabs right after, and laying a big hub out can take one long frame. So the
-- window takes its starting pose once the build is done, and moves once that
-- frame has been drawn; a tween started earlier would be over before anyone
-- saw it.
function Visibility:pop(firstOpen)
	if not self.root.Visible then
		return
	end
	self.motionGeneration = (self.motionGeneration or 0) + 1
	local generation = self.motionGeneration
	local look = Styles.pick("Open", nil, self)
	if Motion.reduced then
		return
	end
	local timing = look.timing or "base"
	local function start()
		local rest = { position = self.root.Position, size = self.root.Size }
		if look.scale then
			self.uiScale.Scale = self.scale * look.scale
		end
		if look.offset then
			self.root.Position = rest.position + UDim2.fromOffset(look.offset.X, look.offset.Y)
		end
		local unroll = look.unroll and not self.minimized
		if unroll then
			self.root.Size = UDim2.fromOffset(rest.size.X.Offset, self.topbarHeight)
		end
		local function move()
			if look.scale then
				Motion.tween(self.uiScale, timing, { Scale = self.scale })
			end
			if look.offset then
				Motion.tween(self.root, timing, { Position = rest.position })
			end
			if unroll then
				Motion.tween(self.root, "slow", { Size = rest.size })
			end
		end
		local function settle()
			self.uiScale.Scale = self.scale
			self.root.Position, self.root.Size = rest.position, rest.size
		end
		return move, settle
	end
	if not firstOpen then
		local move = start()
		move()
		return
	end
	task.defer(function()
		if generation ~= self.motionGeneration or self.scope.cleaned or not self.root.Visible then
			return
		end
		local move, settle = start()
		RunService.RenderStepped:Wait()
		RunService.Heartbeat:Wait()
		if self.scope.cleaned then
			return
		end
		-- Hidden or shown again in the meantime: arrive without the motion.
		if generation ~= self.motionGeneration then
			settle()
		else
			move()
		end
	end)
end

-- The reverse of pop, then `done` once the window may be hidden.
function Visibility:unpop(done)
	self.motionGeneration = (self.motionGeneration or 0) + 1
	local generation = self.motionGeneration
	local look = Styles.pick("Open", nil, self)
	-- Leaving is animated only when the hub chose an Open look; the default
	-- hides at once, as it always has.
	if Motion.reduced or not self.styles.Open or not self.root.Visible or not (look.scale or look.offset or look.unroll) then
		done()
		return
	end
	if look.scale then
		Motion.tween(self.uiScale, "fast", { Scale = self.scale * look.scale })
	end
	local rest = self.root.Position
	if look.offset then
		Motion.tween(self.root, "fast", { Position = rest + UDim2.fromOffset(look.offset.X, look.offset.Y) })
	end
	if look.unroll then
		Motion.tween(self.root, "fast", { Size = UDim2.fromOffset(self.root.Size.X.Offset, self.topbarHeight) })
	end
	task.delay(0.13, function()
		if generation ~= self.motionGeneration or self.scope.cleaned then
			return
		end
		done()
		-- Back to rest, unseen, so the next show starts from the right place.
		self.uiScale.Scale = self.scale
		self:layout()
	end)
end

-- Where minimising goes. With the sidebar header there is no top bar to
-- fold up to, so "Topbar" docks to the pill instead.
function Visibility:minimizeMode()
	if self.sidebarHeader and self.minimizeStyle == "Topbar" then
		return "Pill"
	end
	return self.minimizeStyle
end

-- Shows whichever piece stands for the window right now: the window
-- itself, the pill or chip it was minimised to, or the open button a hidden
-- window leaves behind.
function Visibility:refreshVisibility()
	for _, hook in self.visibilityHooks or {} do
		task.defer(hook)
	end
	local mode = self:minimizeMode()
	local docked = self.minimized and mode ~= "Topbar"
	self.root.Visible = self.Visible and not docked
	self.pill.Visible = self.Visible and docked and mode == "Pill"
	-- A phone has no menu key, so a hidden window always leaves a button to bring it back.
	self.openButton.Visible = (self.Visible and docked and mode == "Chip")
		or (not self.Visible and (self.library.touch or self.options.OpenButton == true))
end

-- What a press on the pill or the open button does.
function Visibility:restore()
	if self.Visible then
		self:Minimize(false)
	else
		self:Show()
	end
end

function Visibility:Show()
	local hidden = not self.root.Visible
	self.Visible = true
	self:refreshVisibility()
	if hidden then
		self:pop()
	end
end

function Visibility:Hide()
	Popup.close(self.library)
	self.Visible = false
	self:unpop(function()
		if not self.Visible then
			self:refreshVisibility()
		end
	end)
	if not self.openButton.Visible and not self.hinted and self.toggleKey then
		self.hinted = true
		self:Notify({ Title = Strings.get("Menu hidden"), Content = Strings.get("Press {key} to open it again.", { key = self.toggleKey.Name }) })
	end
end

function Visibility:Toggle()
	if self.Visible then
		self:Hide()
	else
		self:Show()
	end
end

-- The menu key. When the hub minimises to a pill or the round chip, the key
-- folds the window to that and back instead of hiding it, so the player
-- always has something on screen to press.
function Visibility:menuKey()
	local folds = self:minimizeMode() ~= "Topbar" and self.options.Minimizable ~= false
	if not folds or not self.Visible then
		self:Toggle()
	else
		self:Minimize(not self.minimized)
	end
end

function Visibility:Minimize(minimized)
	self.minimized = minimized == true
	if self.minimizeGlyph then
		Icons.apply(self.minimizeGlyph, if self.minimized then "maximize-2" else "minus")
	end
	Popup.close(self.library)
	self:layout()
	self:refreshVisibility()
	Switches.applyBlur(self)
end

-- "Topbar" folds the window to its top bar, "Pill" swaps it for a small
-- titled pill and "Chip" for the round open button.
function Visibility:SetMinimizeStyle(name)
	if not MINIMIZE[name] then
		return false
	end
	self.minimizeStyle = name
	self:layout()
	self:refreshVisibility()
	self:savePreferences()
	return true
end

-- Settings ------------------------------------------------------------------

return Visibility
