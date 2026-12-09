-- The top bar: title, version, hub image, search slot and the window buttons.
-- Window.luau copies these methods onto every window.

local Assets = require("../Core/Assets")
local Create = require("../Core/Create")
local Drag = require("../Core/Drag")
local Env = require("../Core/Env")
local Hairline = require("../Core/Hairline")
local Header = require("./Header")
local Icons = require("../Core/Icons")
local Motion = require("../Core/Motion")
local Profile = require("../Features/Profile")
local Strings = require("../Core/Strings")
local Styles = require("../Core/Styles")
local Theme = require("../Core/Theme")

local Topbar = {}

-- The minimise and close buttons (kind "Controls"): icons on the right, or
-- three coloured dots on the left.
Styles.register("Controls", "Default", {})
Styles.register("Controls", "Mac", { dots = true })

-- The picture before the title (kind "TopbarImage"): corner is its radius
-- (-1 round), ring adds an accent outline, dot a small status dot.
Styles.register("TopbarImage", "Circle", { corner = -1 })
Styles.register("TopbarImage", "Rounded", { corner = 8 })
Styles.register("TopbarImage", "Square", { corner = 3 })
Styles.register("TopbarImage", "Squircle", { corner = 11, size = 30 })
Styles.register("TopbarImage", "Ring", { corner = -1, ring = true })
Styles.register("TopbarImage", "Badge", { corner = 8, dot = true })

function Topbar:buildTopbar()
	local scope = self.scope
	local header = self.header
	local topbar = Create.new("Frame", { Name = "Topbar", Size = UDim2.new(1, 0, 0, self.topbarHeight), ZIndex = 3, Parent = self.root })
	self.topbar = topbar
	self.topbarSeam = Hairline.new("X", "stroke", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Parent = topbar })

	local brand = Create.new("Frame", { Name = "Brand", Size = UDim2.fromScale(1, 1), Parent = topbar })
	self.brand = brand
	local inset = Create.padding(brand, 16, 0)
	Create.list(brand, "Horizontal", if header.image then 12 else 10)
	local heading
	if header.wordmark then
		Header.wordmark(self, brand)
		heading = brand
	else
		local picture = self.options.TopbarImage
		if picture == true then
			picture = self.Icon
		end
		if picture then
			self:buildTopbarImage(brand, picture)
		elseif self.Icon then
			Create.icon(self.Icon, header.icon or 20, "accent", brand)
		end
		local titles = Create.new("Frame", { Name = "Titles", Size = UDim2.fromScale(0, 1), LayoutOrder = 1, Parent = brand }, {
			Create.new("UIFlexItem", { FlexMode = Enum.UIFlexMode.Fill }),
		})
		Create.list(titles, "Vertical", 0, { VerticalAlignment = Enum.VerticalAlignment.Center })
		heading = Create.new("Frame", { Name = "Heading", Size = UDim2.new(1, 0, 0, (header.title or 14) + 4), ClipsDescendants = true, Parent = titles })
		Create.list(heading, "Horizontal", 8)
		-- A long title gives way to the version tag and ends in an ellipsis
		-- rather than being cut off mid-letter.
		self.titleLabel = Create.new("TextLabel", {
			Name = "Title",
			Size = UDim2.fromScale(0, 1),
			AutomaticSize = Enum.AutomaticSize.X,
			Text = self.Title,
			TextSize = header.title or 14,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Weight = "bold",
			Theme = { TextColor3 = "text" },
			Parent = heading,
		}, {
			Create.new("UIFlexItem", { FlexMode = Enum.UIFlexMode.Shrink }),
		})
		self.subtitleLabel = Create.new("TextLabel", {
			Name = "Subtitle",
			Size = UDim2.new(1, 0, 0, (header.subtitle or 12) + 3),
			Text = self.Subtitle or "",
			TextSize = header.subtitle or 12,
			TextTruncate = Enum.TextTruncate.AtEnd,
			LayoutOrder = 1,
			Visible = self.Subtitle ~= nil,
			Theme = { TextColor3 = "textMuted" },
			Parent = titles,
		})
	end
	-- The version tag beside the title: shown when the hub gives a Version
	-- and has not set ShowVersion to false.
	self.versionTag = Create.new("TextLabel", {
		Name = "Version",
		Size = if header.wordmark then UDim2.fromOffset(0, 20) else UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = tostring(self.options.Version or ""),
		TextSize = 12,
		Weight = "medium",
		LayoutOrder = 1,
		BackgroundTransparency = 0.85,
		Visible = self.options.Version ~= nil and self.options.ShowVersion ~= false,
		Theme = { BackgroundColor3 = "accent", TextColor3 = "accent" },
		Parent = heading,
	})
	Create.corner(5, self.versionTag)
	Create.padding(self.versionTag, 6, 0)
	-- Kept apart from the sidebar header's own labels, which come and go.
	self.topbarTitle, self.topbarSubtitle = self.titleLabel, self.subtitleLabel

	local actions = Create.new("Frame", {
		Name = "Actions",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -6, 0, 0),
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		Parent = topbar,
	})
	Create.list(actions, "Horizontal", 2, { HorizontalAlignment = Enum.HorizontalAlignment.Right })
	-- The title gives up exactly the room the actions take, so neither overlaps.
	scope:connect(actions:GetPropertyChangedSignal("AbsoluteSize"), function()
		inset.PaddingRight = UDim.new(0, actions.AbsoluteSize.X / self.scale + 14)
	end)

	local search, box = Header.searchBox(self, scope, actions, UDim2.fromOffset(170, 30))
	self.searchFrame, self.searchBox = search, box
	self.topbarSearch, self.topbarBox = search, box
	search.Visible = self.options.Search ~= false
	scope:connect(box.Focused, function()
		self:fitTopbarSearch()
	end)
	scope:connect(box.FocusLost, function()
		self:fitTopbarSearch()
	end)

	self.chipHolder = Create.new("Frame", {
		Name = "Profile",
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		LayoutOrder = 1,
		Parent = actions,
	})
	Create.list(self.chipHolder, "Horizontal", 0)

	local function action(icon, order, callback)
		local button = Create.new("TextButton", { Name = icon, Text = "", Size = UDim2.new(0, if self.library.touch then 44 else 40, 1, 0), LayoutOrder = order, Parent = actions })
		local glyph = Create.centred(Create.icon(icon, 16, "textMuted", button))
		scope:connect(button.MouseEnter, function()
			Theme.bind(glyph, "ImageColor3", "text")
		end)
		scope:connect(button.MouseLeave, function()
			Theme.bind(glyph, "ImageColor3", "textMuted")
		end)
		scope:connect(button.Activated, callback)
		return glyph
	end
	self.topbarActions, self.topbarAction = actions, action
	if self.options.SidebarToggle then
		-- Folds the sidebar to its icon rail and back.
		action("panel-left", 1.5, function()
			self:SetTabStyle(if self.tabStyle == "Sidebar" then "Rail" else "Sidebar")
		end)
	end
	if Styles.pick("Controls", nil, self).dots then
		self.dots = self:buildDots(brand)
	else
		-- Both are always made, so Window:Set can bring back one the hub hid.
		self.minimizeGlyph = action("minus", 2, function()
			self:Minimize(not self.minimized)
		end)
		self.minimizeButton = self.minimizeGlyph.Parent
		self.minimizeButton.Visible = self.options.Minimizable ~= false
		self.closeButton = action("x", 3, function()
			self:Hide()
		end).Parent
		self.closeButton.Visible = self.options.Close ~= false
	end

	Drag.move(scope, topbar, self.root, self:dragOptions())
end

-- How the top bar (or the sidebar's logo) drags the window: not while the
-- hub has locked it, and snapped and saved where it is let go.
function Topbar:dragOptions()
	return {
		enabled = function()
			return not self.dragLocked
		end,
		onMoved = function()
			local corner = self.root.AbsolutePosition - self.gui.AbsolutePosition
			self.placed = self:snap(Vector2.new(math.round(corner.X), math.round(corner.Y)))
			self:layout()
			self:savePreferences()
		end,
	}
end

-- The hub's own picture before its title, in one of the TopbarImage looks.
-- Any image source works: an icon name, an asset id, a URL or a file.
function Topbar:buildTopbarImage(brand, source)
	local look = Styles.pick("TopbarImage", self.options.TopbarImageStyle, self)
	local size = self.header.image or look.size or 28
	local holder = Create.new("Frame", { Name = "TopbarImage", Size = UDim2.fromOffset(size, size), Parent = brand })
	local image = Create.new("ImageLabel", {
		Name = "Image",
		Size = UDim2.fromScale(1, 1),
		ScaleType = Enum.ScaleType.Crop,
		Theme = { BackgroundColor3 = "raised" },
		Parent = holder,
	})
	Create.corner(look.corner or -1, image)
	-- An icon name is tinted like the old icon; a picture keeps its colours.
	if Assets.kind(source) == nil and type(source) == "string" then
		image.BackgroundTransparency = 1
		image.ScaleType = Enum.ScaleType.Fit
		Theme.bind(image, "ImageColor3", "accent")
	end
	Icons.apply(image, source)
	if look.ring then
		Create.new("UIStroke", { Thickness = 2, Theme = { Color = "accent" }, Parent = image })
	end
	if look.dot then
		local dot = Create.new("Frame", {
			Name = "Dot",
			Size = UDim2.fromOffset(9, 9),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(1, -1, 1, -1),
			ZIndex = 2,
			Theme = { BackgroundColor3 = "success" },
			Parent = holder,
		})
		Create.corner(-1, dot)
		Create.new("UIStroke", { Thickness = 2, Theme = { Color = "background" }, Parent = dot })
	end
	self.topbarImage = image
	return image
end

-- Close, minimise and a size switch as three coloured dots on the left of
-- the top bar. Each shows its glyph while the pointer is over the group.
function Topbar:buildDots(brand)
	local scope = self.scope
	local size = if self.library.touch then 18 else 13
	local group = Create.new("Frame", { Name = "Dots", Size = UDim2.fromOffset(size * 3 + 16, size), LayoutOrder = -1, Parent = brand })
	Create.list(group, "Horizontal", 8)
	local glyphs = {}
	local function dot(role, icon, order, callback)
		local button = Create.new("TextButton", { Name = icon, Text = "", Size = UDim2.fromOffset(size, size), LayoutOrder = order, Theme = { BackgroundColor3 = role }, Parent = group })
		Create.corner(-1, button)
		local glyph = Create.centred(Create.icon(icon, size - 5, "background", button))
		glyph.ImageTransparency = 1
		table.insert(glyphs, glyph)
		scope:connect(button.Activated, callback)
		return glyph
	end
	self.closeButton = dot("danger", "x", 1, function()
		self:Hide()
	end).Parent
	self.closeButton.Visible = self.options.Close ~= false
	self.minimizeGlyph = dot("warning", "minus", 2, function()
		self:Minimize(not self.minimized)
	end)
	self.minimizeButton = self.minimizeGlyph.Parent
	self.minimizeButton.Visible = self.options.Minimizable ~= false
	-- The third dot switches between the hub's size and a larger one.
	dot("success", "maximize-2", 3, function()
		local large = Vector2.new(1100, 700)
		if self.size.X >= large.X and self.size.Y >= large.Y and self.smallSize then
			self.size, self.smallSize = self.smallSize, nil
		else
			self.smallSize, self.size = self.size, large
		end
		self:layout()
		self:savePreferences()
	end)
	scope:connect(group.MouseEnter, function()
		for _, glyph in glyphs do
			Motion.tween(glyph, "fast", { ImageTransparency = 0.2 })
		end
	end)
	scope:connect(group.MouseLeave, function()
		for _, glyph in glyphs do
			Motion.tween(glyph, "fast", { ImageTransparency = 1 })
		end
	end)
	return group
end

-- Adds a button to the top bar, left of the window's own. Options: Icon,
-- Callback. Returns { Destroy }.
function Topbar:AddTopbarButton(options)
	options = options or {}
	self.extraButtons = (self.extraButtons or 0) + 1
	local glyph = self.topbarAction(options.Icon or "circle", 1 + self.extraButtons / 100, function()
		Env.call("Top bar button", options.Callback)
	end)
	local button = glyph.Parent
	return {
		Destroy = function()
			button:Destroy()
		end,
	}
end

-- On a narrow window the top-bar search folds to its magnifier, so the
-- title keeps its room. It opens while it has focus or holds a query.
function Topbar:fitTopbarSearch()
	local search, box = self.topbarSearch, self.topbarBox
	local folded = self.narrowTopbar and not box:IsFocused() and box.Text == ""
	search.Size = UDim2.fromOffset(if folded then 34 elseif self.narrowTopbar then 150 else 170, 30)
	-- Folded, the box covers the whole button so a press anywhere on it focuses it.
	box.Position = UDim2.fromOffset(if folded then 0 else 32, 0)
	box.Size = if folded then UDim2.fromScale(1, 1) else UDim2.new(1, -38, 1, 0)
	box.PlaceholderText = if folded then "" else Strings.get("Search")
end

function Topbar:SetTitle(title)
	self.Title = title
	-- The top bar's title and, with the sidebar header, the sidebar's logo text.
	for _, label in { self.topbarTitle, self.titleLabel, self.pillLabel } do
		label.Text = title
	end
end

-- Sets the text of the version tag; nil or "" hides it.
function Topbar:SetVersion(version)
	local text = if version == nil then "" else tostring(version)
	self.options.Version = if text == "" then nil else text
	self.versionTag.Text = text
	self.versionTag.Visible = text ~= "" and self.options.ShowVersion ~= false
end

-- Shows or hides the version tag without changing its text.
function Topbar:SetVersionVisible(visible)
	self.options.ShowVersion = visible == true
	self.versionTag.Visible = visible == true and self.options.Version ~= nil
end

function Topbar:SetSubtitle(subtitle)
	self.Subtitle = subtitle
	local shown = subtitle ~= nil and subtitle ~= ""
	for _, label in { self.topbarSubtitle, self.subtitleLabel } do
		label.Text = subtitle or ""
		-- The Wordmark header shows the logo in place of the titles.
		label.Visible = shown and not (label == self.topbarSubtitle and self.header.wordmark)
	end
end

return Topbar
