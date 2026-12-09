-- The window's edges: the focus ring, snapping to screen corners and the
-- resize grip. Window.luau copies these methods onto every window.

local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")

local Create = require("../Core/Create")
local Resize = require("../Core/Resize")
local Theme = require("../Core/Theme")

local Frame = {}

-- Snapping pulls a dragged window to a screen edge or the centre line
-- within this many pixels.
local SNAP = 18
local MIN_SIZE = Vector2.new(420, 300)
-- An accent ring that marks the control a gamepad (or the keyboard's UI
-- navigation) has selected, in place of Roblox's default box. With a
-- gamepad, ButtonSelect shows the window and puts the selection on its
-- first tab.
function Frame:buildFocusRing()
	local ring = Create.new("Frame", { Name = "FocusRing", Size = UDim2.new(1, 6, 1, 6), Position = UDim2.fromOffset(-3, -3), BackgroundTransparency = 1 })
	Create.corner(10, ring)
	Create.new("UIStroke", { Thickness = 2, Theme = { Color = "focus" }, Parent = ring })
	self.scope:add(ring)
	local function mark(instance)
		if instance:IsA("GuiButton") or instance:IsA("TextBox") then
			instance.SelectionImageObject = ring
		end
	end
	for _, instance in self.gui:GetDescendants() do
		mark(instance)
	end
	self.scope:connect(self.gui.DescendantAdded, mark)
	self.scope:connect(UserInputService.InputBegan, function(input, processed)
		if processed or input.KeyCode ~= Enum.KeyCode.ButtonSelect then
			return
		end
		self:Toggle()
		if self.Visible and self.selected and self.selected.button then
			GuiService.SelectedObject = self.selected.button
		end
	end)
end

-- With Snap on, a window dropped near a screen edge or the centre line
-- lines up with it.
function Frame:snap(corner)
	if not self.options.Snap then
		return corner
	end
	local view = self.gui.AbsoluteSize
	local shown = self.root.AbsoluteSize
	local margin = 8
	local x, y = corner.X, corner.Y
	if math.abs(x - margin) < SNAP then
		x = margin
	elseif math.abs(x + shown.X - (view.X - margin)) < SNAP then
		x = view.X - margin - shown.X
	elseif math.abs(x + shown.X / 2 - view.X / 2) < SNAP then
		x = view.X / 2 - shown.X / 2
	end
	if math.abs(y - margin) < SNAP then
		y = margin
	elseif math.abs(y + shown.Y - (view.Y - margin)) < SNAP then
		y = view.Y - margin - shown.Y
	end
	return Vector2.new(math.round(x), math.round(y))
end

-- A corner grip for mouse users. A press pins the window's top-left corner
-- where it is on screen, so the bottom-right corner moves one for one with
-- the pointer, and the size stops at the screen edge instead of running
-- ahead of what is shown.
function Frame:buildGrip()
	local grip = Create.new("TextButton", {
		Name = "Resize",
		Text = "",
		Size = UDim2.fromOffset(18, 18),
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -2, 1, -2),
		ZIndex = 10,
		Parent = self.root,
	})
	self.grip = grip
	for _, offset in { Vector2.new(12, 12), Vector2.new(7, 12), Vector2.new(12, 7) } do
		Create.new("Frame", {
			Size = UDim2.fromOffset(2, 2),
			Position = UDim2.fromOffset(offset.X, offset.Y),
			Theme = { BackgroundColor3 = "textMuted" },
			Parent = grip,
		})
	end
	Resize.grip(self.scope, grip, function()
		if self.minimized then
			return nil
		end
		local root, scale = self.root, self.scale
		local shown = Vector2.new(root.Size.X.Offset, root.Size.Y.Offset)
		local corner = Vector2.new(root.Position.X.Offset, root.Position.Y.Offset) - shown * scale / 2
		self.placed = Vector2.new(math.round(corner.X), math.round(corner.Y))
		local room = self.gui.AbsoluteSize - self.placed - Vector2.new(8, 8)
		return { size = shown, scale = scale, min = MIN_SIZE, max = room / scale }
	end, function(size)
		self.size = size
		self:layout()
	end, function()
		self:savePreferences()
	end)
end

return Frame
