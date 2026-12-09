-- The tab list in each layout: sidebar, rail, top strip and dock. Window.luau
-- copies these methods onto every window.

local Create = require("../Core/Create")
local Hairline = require("../Core/Hairline")
local Header = require("./Header")
local Layout = require("./Layout")
local Popup = require("../Overlays/Popup")
local Profile = require("../Features/Profile")
local TabOrder = require("./TabOrder")
local Theme = require("../Core/Theme")

local LANES, STRIPS = Layout.LANES, Layout.STRIPS

local Navigation = {}

-- The group key for tabs the player pinned to the top of the navigation.
local PINNED = "Pinned (Halcyon)"
-- The width of a side navigation style, or nil for the strips. The hub's
-- SidebarWidth sets the sidebar's.
function Navigation:lane(style)
	if style == "Sidebar" and tonumber(self.options.SidebarWidth) then
		return math.clamp(math.floor(self.options.SidebarWidth), 150, 280)
	end
	return LANES[style]
end

-- Rebuilds the tab buttons for the active style. The pages, the selected tab
-- and every element value stay as they are; only the navigation is redrawn.
-- When the names on the top strip don't fit, every tab but the open one folds
-- to its icon, so no name is ever cut off. Tabs without an icon keep theirs.
function Navigation:fitStrip(list, scope)
	local layout = list:FindFirstChildOfClass("UIListLayout")
	-- `full` is the width with every name showing; only measured while they do,
	-- or folding would make room, unfold, and fold again without end.
	local folded, full = false, 0
	local function reveal()
		local open = self.selected and self.selected.button
		if not open or list.AbsoluteSize.X <= 0 then
			return
		end
		local left = open.AbsolutePosition.X - list.AbsolutePosition.X + list.CanvasPosition.X
		local right = left + open.AbsoluteSize.X
		if right > list.CanvasPosition.X + list.AbsoluteSize.X then
			list.CanvasPosition = Vector2.new(right - list.AbsoluteSize.X + 8, 0)
		elseif left < list.CanvasPosition.X then
			list.CanvasPosition = Vector2.new(math.max(left - 8, 0), 0)
		end
	end
	local function apply()
		for _, tab in self.tabs do
			if tab.button and tab.Icon then
				tab.buttonLabel.Visible = not folded or tab == self.selected
			end
		end
		task.defer(function()
			if not scope.cleaned then
				reveal()
			end
		end)
	end
	local function measure()
		if list.AbsoluteSize.X <= 0 then
			return
		end
		if not folded then
			full = layout.AbsoluteContentSize.X + 16
		end
		local needed = full > list.AbsoluteSize.X
		if needed ~= folded then
			folded = needed
			apply()
		end
	end
	scope:connect(list:GetPropertyChangedSignal("AbsoluteSize"), measure)
	scope:connect(layout:GetPropertyChangedSignal("AbsoluteContentSize"), measure)
	scope:connect(self.TabChanged, apply)
	measure()
end

function Navigation:buildNav()
	if self.navScope then
		self.scope:release(self.navScope)
	end
	Popup.close(self.library)
	local scope = self.scope:child()
	self.navScope = scope
	local style = self.activeStyle
	local lane, strip = self:lane(style), STRIPS[style]
	-- The sidebar header needs the full sidebar to carry the logo.
	local sidebarHeader = self.header.sidebar == true and style == "Sidebar"
	Header.apply(self, sidebarHeader)
	local top = if sidebarHeader then Header.STRIP else 0

	local host = Create.new("Frame", { Name = "Navigation", Parent = self.body })
	scope:add(host)
	self.navHost = host
	local seam = Hairline.new(if lane then "Y" else "X", "stroke", { ZIndex = 2, Parent = host })
	local list

	if lane then
		host.Size = UDim2.new(0, lane, 1, 0)
		seam.AnchorPoint = Vector2.new(1, 0)
		seam.Position = UDim2.fromScale(1, 0)
		self.pages.Position = UDim2.fromOffset(lane, top)
		self.pages.Size = UDim2.new(1, -lane, 1, -top)

		local column = Create.new("Frame", { Name = "Column", Size = UDim2.new(1, -1, 1, 0), Parent = host })
		Create.list(column, "Vertical", 0)
		if sidebarHeader then
			Header.sidebarTop(self, scope, column)
		end
		list = Create.new("ScrollingFrame", { Name = "Tabs", Size = UDim2.fromScale(1, 0), ScrollBarThickness = 0, Parent = column }, {
			Create.new("UIFlexItem", { FlexMode = Enum.UIFlexMode.Fill }),
		})
		Create.padding(list, 8)
		Create.list(list, "Vertical", 2)
		if self.profile.Enabled then
			Hairline.new("X", "stroke", { LayoutOrder = 1, Parent = column })
			local footer = Create.new("Frame", {
				Name = "Footer",
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				LayoutOrder = 2,
				Parent = column,
			})
			Create.list(footer, "Vertical", 0, { HorizontalAlignment = Enum.HorizontalAlignment.Center })
			if style == "Sidebar" then
				Profile.card(self, scope, footer)
			else
				Profile.chip(self, scope, footer)
			end
		end
	else
		host.Size = UDim2.new(1, 0, 0, strip)
		list = Create.new("ScrollingFrame", {
			Name = "Tabs",
			Size = UDim2.new(1, 0, 1, -1),
			ScrollBarThickness = 0,
			ScrollingDirection = Enum.ScrollingDirection.X,
			AutomaticCanvasSize = Enum.AutomaticSize.X,
			Parent = host,
		})
		if style == "Top" then
			seam.AnchorPoint = Vector2.new(0, 1)
			seam.Position = UDim2.fromScale(0, 1)
			self.pages.Position = UDim2.fromOffset(0, strip)
			Create.padding(list, 8, 0)
			Create.list(list, "Horizontal", 4)
		else
			host.AnchorPoint = Vector2.new(0, 1)
			host.Position = UDim2.fromScale(0, 1)
			list.Position = UDim2.fromOffset(0, 1)
			self.pages.Position = UDim2.fromOffset(0, 0)
			Create.padding(list, 6, 4)
			Create.list(list, "Horizontal", 2, { HorizontalFlex = Enum.UIFlexAlignment.Fill })
		end
		self.pages.Size = UDim2.new(1, 0, 1, -strip)
	end

	local order, group = 0, nil
	for _, tab in self:navOrder() do
		if tab.Hidden then
			tab.button = nil
			continue
		end
		local heading = self:navGroup(tab)
		if style == "Sidebar" and heading and heading ~= group and heading ~= PINNED then
			order += 1
			self:buildGroupHeading(list, scope, heading, order)
		end
		group = heading
		order += 1
		tab:buildButton(style, list, scope, order)
		if style == "Sidebar" and heading and self.collapsedGroups[heading] then
			tab.button.Visible = false
		end
		if self.tabOrder then
			TabOrder.attach(self, tab, scope, self:lane(style) ~= nil)
		end
	end
	if style == "Top" then
		self:fitStrip(list, scope)
	end

	self.chipHolder:ClearAllChildren()
	Create.list(self.chipHolder, "Horizontal", 0)
	if self.profile.Enabled and not lane then
		Profile.chip(self, scope, self.chipHolder)
	end
	self:paintTabs()
end

-- The heading above a group of tabs in the sidebar. Unless the hub turned
-- `CollapsibleGroups` off, pressing it folds the group away; the choice is
-- saved with the other interface preferences.
function Navigation:buildGroupHeading(parent, scope, name, order)
	local collapsible = self.options.CollapsibleGroups ~= false
	local heading = Create.new(if collapsible then "TextButton" else "Frame", {
		Name = "Group",
		Size = UDim2.new(1, 0, 0, if collapsible and self.library.touch then 40 else 28),
		LayoutOrder = order,
		Parent = parent,
	})
	local label = Create.new("TextLabel", {
		Name = "Title",
		Position = UDim2.fromOffset(10, 0),
		Size = UDim2.new(1, -34, 1, 0),
		Text = name,
		TextSize = 12,
		Weight = "medium",
		TextTruncate = Enum.TextTruncate.AtEnd,
		Theme = { TextColor3 = "textMuted" },
		Parent = heading,
	})
	if not collapsible then
		return
	end

	local arrow = Create.icon("chevron-down", 14, "textMuted", heading)
	arrow.AnchorPoint = Vector2.new(1, 0.5)
	arrow.Position = UDim2.new(1, -10, 0.5, 0)
	arrow.Rotation = if self.collapsedGroups[name] then -90 else 0
	scope:connect(heading.MouseEnter, function()
		Theme.bind(label, "TextColor3", "text")
		Theme.bind(arrow, "ImageColor3", "text")
	end)
	scope:connect(heading.MouseLeave, function()
		Theme.bind(label, "TextColor3", "textMuted")
		Theme.bind(arrow, "ImageColor3", "textMuted")
	end)
	scope:connect(heading.Activated, function()
		self:SetGroupCollapsed(name, not self.collapsedGroups[name])
	end)
end

function Navigation:SetGroupCollapsed(name, collapsed)
	self.collapsedGroups[name] = if collapsed then true else nil
	self:buildNav()
	self:savePreferences()
end

-- The tabs in the order the navigation lists them: as they were made, but
-- kept together under their sidebar heading, and the update log last in its
-- group. A hub that builds its tabs a frame apart gets its update log made
-- at the first pause, early, and it still belongs at the end.
-- The sidebar heading a tab sits under: its Group, or the pinned tabs'
-- own place at the top, which shows no heading.
function Navigation:navGroup(tab)
	if TabOrder.isPinned(self, tab) then
		return PINNED
	end
	return tab.Group
end

function Navigation:navOrder()
	local rank, made = {}, {}
	for index, tab in self.tabs do
		-- A place the player dragged the tab to wins over the order it was made in.
		local placed = TabOrder.position(self, tab)
		made[tab] = if placed then placed else 1000 + index
		local key = self:navGroup(tab) or ""
		if rank[key] == nil and not tab.trailing then
			rank[key] = if TabOrder.isPinned(self, tab) then -1 else index
		end
	end
	local ordered = table.clone(self.tabs)
	table.sort(ordered, function(a, b)
		local first, second = rank[self:navGroup(a) or ""] or math.huge, rank[self:navGroup(b) or ""] or math.huge
		if first ~= second then
			return first < second
		end
		if (a.trailing == true) ~= (b.trailing == true) then
			return b.trailing == true
		end
		return made[a] < made[b]
	end)
	return ordered
end

function Navigation:paintTabs()
	local open = self.selected
	local root = open and (open.rootTab or open)
	local found = {}
	for _, page in self.subPages do
		found[page.rootTab] = (found[page.rootTab] or 0) + page.matches
	end
	for _, tab in self.tabs do
		tab:paint(tab == root, self.query ~= "" and tab.matches + (found[tab] or 0) == 0)
	end
end

-- A tab was shown or hidden: redraw the navigation, and leave a hidden tab
-- for the first one still shown.
function Navigation:tabShownChanged(tab)
	self:buildNav()
	if tab.Hidden and self.selected == tab then
		for _, other in self.tabs do
			if not other.Hidden then
				self:SelectTab(other)
				break
			end
		end
	elseif not tab.Hidden and (not self.selected or self.selected.Hidden) then
		self:SelectTab(tab)
	end
	self:applySearch()
end

function Navigation:SetTabStyle(name)
	if not (LANES[name] or STRIPS[name]) then
		return false
	end
	self.tabStyle = name
	self:layout()
	self:savePreferences()
	return true
end

return Navigation
