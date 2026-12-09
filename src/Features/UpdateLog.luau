-- The hub's update log: a tab of releases, newest first, each with its
-- changes grouped by kind. Turned on with UpdateLog = true (or a table of
-- settings); releases come from UpdateLog.Updates and Window:AddUpdate.

local Create = require("../Core/Create")
local Panels = require("../Overlays/Panels")
local Row = require("../Elements/Row")
local Strings = require("../Core/Strings")
local Styles = require("../Core/Styles")
local UpdateKinds = require("../Core/UpdateKinds")

local KINDS, ROLES, ICONS = UpdateKinds.order, UpdateKinds.roles, UpdateKinds.icons

-- How releases are drawn (kind "UpdateLog").
--   section  the Section look each release uses
--   compact  entries as single lines without kind headings
Styles.register("UpdateLog", "Timeline", { section = "Accent" })
Styles.register("UpdateLog", "Cards", { section = "Card" })
Styles.register("UpdateLog", "Compact", { section = "Outlined", compact = true })

local UpdateLog = {}

-- Version strings compare number by number: 2.10 is newer than 2.9.
local function newer(a, b)
	local left, right = {}, {}
	for number in string.gmatch(tostring(a.Version or ""), "%d+") do
		table.insert(left, tonumber(number))
	end
	for number in string.gmatch(tostring(b.Version or ""), "%d+") do
		table.insert(right, tonumber(number))
	end
	for index = 1, math.max(#left, #right) do
		local x, y = left[index] or 0, right[index] or 0
		if x ~= y then
			return x > y
		end
	end
	return (a.order or 0) > (b.order or 0)
end

local function entriesOf(update)
	return UpdateKinds.entries(update.Entries)
end

-- The release header's icon sits this far in from the card's edge. Text in a
-- release lines up with it.
local HEADER_INSET = 14

-- A row in a release adds its own padding on top of the section's. This takes
-- that back out, so the text starts on the header icon's edge.
local function alignWithHeader(frame, section)
	local inner = section.rows:FindFirstChildOfClass("UIPadding")
	local padding = frame:FindFirstChildOfClass("UIPadding")
	if inner and padding then
		padding.PaddingLeft = UDim.new(0, math.max(HEADER_INSET - inner.PaddingLeft.Offset, 0))
		padding.PaddingRight = UDim.new(0, math.max(HEADER_INSET - inner.PaddingRight.Offset, 0))
	end
end

-- One kind's changes inside a release: its label, then each change. In the
-- compact look each change is a single tagged line.
local function group(section, kind, items, compact, counted)
	local row = Row.new(section, { Title = "" }, { bare = true, compact = true })
	local handle = row.handle
	alignWithHeader(row.content, section)
	local body = Create.new("Frame", { Name = "Group", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = row.content })
	Create.list(body, "Vertical", 10)
	local role = ROLES[kind]
	if not compact then
		Panels.kindLabel(body, kind, role, ICONS[kind], if counted then #items else nil)
	end
	local words = {}
	for index, item in items do
		local line = Create.new("Frame", { Name = "Change", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = index + 1, Parent = body })
		Create.list(line, "Horizontal", 8, { VerticalAlignment = Enum.VerticalAlignment.Top })
		if compact then
			local tag = Create.new("TextLabel", {
				Name = "Tag",
				Size = UDim2.fromOffset(78, 18),
				Text = string.upper(kind),
				TextSize = 12,
				Weight = "bold",
				TextXAlignment = Enum.TextXAlignment.Center,
				BackgroundTransparency = 0.85,
				Theme = { BackgroundColor3 = role, TextColor3 = role },
				Parent = line,
			})
			Create.corner(4, tag)
		end
		-- The feature name sits above what it does, when the entry has one.
		local column = Create.new("Frame", {
			Name = "Words",
			Size = UDim2.fromScale(0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Parent = line,
		}, { Create.new("UIFlexItem", { FlexMode = Enum.UIFlexMode.Fill }) })
		Create.list(column, "Vertical", 2)
		if item.Title then
			Create.new("TextLabel", {
				Name = "Title",
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				TextWrapped = true,
				TextSize = 14,
				Weight = "bold",
				LayoutOrder = 1,
				Text = item.Title,
				Theme = { TextColor3 = "text" },
				Parent = column,
			})
		end
		Create.new("TextLabel", {
			Name = "Text",
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			TextWrapped = true,
			RichText = true,
			TextSize = 13,
			LayoutOrder = 2,
			Text = item.Text,
			Theme = { TextColor3 = if item.Title then "textMuted" else "text" },
			Parent = column,
		})
		table.insert(words, item.Title and (item.Title .. " " .. item.Text) or item.Text)
	end
	handle.SearchExtra = kind .. " " .. table.concat(words, " ")
	handle.SearchText = string.lower(handle.SearchExtra)
	handle.Kind = "UpdateGroup"
	handle.UpdateKind = kind
	local entry = { handle = handle, section = section }
	table.insert(section.entries, entry)
	handle.scope:add(function()
		local index = table.find(section.entries, entry)
		if index then
			table.remove(section.entries, index)
		end
	end)
	return handle
end

-- "4 new  1 fixed  1 removed" under a release's title. It belongs to the
-- section itself, not its rows, so it still shows while the release is
-- folded and a player can see what an old release held without opening it.
local function summarise(section, entries)
	local counts = UpdateKinds.counts(entries)
	if #counts == 0 then
		return
	end
	local line = Create.new("Frame", {
		Name = "Summary",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Parent = section.root,
	})
	Create.padding(line, HEADER_INSET, 0, HEADER_INSET, 10)
	Create.list(line, "Horizontal", 14, { Wraps = true })
	for index, entry in counts do
		local item = Create.new("Frame", {
			Name = "Count",
			Size = UDim2.fromOffset(0, 16),
			AutomaticSize = Enum.AutomaticSize.X,
			LayoutOrder = index,
			Parent = line,
		})
		Create.list(item, "Horizontal", 4)
		Create.new("TextLabel", {
			Name = "Number",
			Size = UDim2.fromOffset(0, 16),
			AutomaticSize = Enum.AutomaticSize.X,
			Text = tostring(entry.count),
			TextSize = 12,
			Weight = "bold",
			Theme = { TextColor3 = ROLES[entry.kind] },
			Parent = item,
		})
		Create.new("TextLabel", {
			Name = "Word",
			Size = UDim2.fromOffset(0, 16),
			AutomaticSize = Enum.AutomaticSize.X,
			Text = string.lower(entry.kind),
			TextSize = 12,
			LayoutOrder = 1,
			Theme = { TextColor3 = "textMuted" },
			Parent = item,
		})
	end
end

function UpdateLog.build(window, settings)
	local look = Styles.pick("UpdateLog", settings.Style, window)
	local tab = window:Tab({
		Title = settings.Title or Strings.get("Updates"),
		Icon = settings.Icon or "clock",
		Group = settings.Group,
		Description = settings.Description,
	})
	local log = { tab = tab, updates = {}, sections = {}, filter = "All", query = "", order = 0 }
	window.updateLog = log
	tab.trailing = true
	window:buildNav()

	-- Search and kind filters sit above the releases when there is enough to
	-- sift through; a short log does not need them.
	local tools = tab:Section({ Title = nil })
	local chips
	local function apply()
		for _, section in log.sections do
			local shown = 0
			for _, entry in section.entries do
				local handle = entry.handle
				-- A tab's sections share one entry list; only this release's rows count.
				if handle.UpdateKind and entry.section == section then
					local visible = (log.filter == "All" or handle.UpdateKind == log.filter)
						and (log.query == "" or string.find(handle.SearchText, log.query, 1, true) ~= nil or string.find(section.searchTitle or "", log.query, 1, true) ~= nil)
					handle:SetVisible(visible)
					if visible then
						shown += 1
					end
				end
			end
			section:SetVisible(shown > 0)
			if shown > 0 and (log.query ~= "" or log.filter ~= "All") then
				section:SetCollapsed(false)
			end
		end
	end
	if settings.Search ~= false then
		tools:Input({
			Title = Strings.get("Search"),
			Placeholder = Strings.get("A version or a word"),
			LeadingIcon = "search",
			Clearable = true,
			Live = true,
			Callback = function(text)
				log.query = string.lower(text or "")
				apply()
			end,
		})
	end
	if settings.Filters ~= false then
		local values = { { Text = Strings.get("All"), Value = "All" } }
		for _, kind in KINDS do
			table.insert(values, { Text = Strings.get(kind), Value = kind })
		end
		chips = tools:Chips({
			Title = Strings.get("Show"),
			Values = values,
			Default = "All",
			Callback = function(kind)
				log.filter = kind or "All"
				apply()
			end,
		})
	end
	log.tools, log.chips = tools, chips

	function log.redraw()
		for _, section in log.sections do
			section:Destroy()
		end
		table.clear(log.sections)
		table.sort(log.updates, function(a, b)
			if (a.Pinned == true) ~= (b.Pinned == true) then
				return a.Pinned == true
			end
			return newer(a, b)
		end)
		for index, update in log.updates do
			local latest = index == 1
			local title = tostring(update.Version or "")
			if update.Title then
				title = if title ~= "" then `{title}  \u{00B7}  {update.Title}` else tostring(update.Title)
			end
			local subtitle = {}
			if update.Date then
				table.insert(subtitle, tostring(update.Date))
			end
			if update.Summary then
				table.insert(subtitle, tostring(update.Summary))
			end
			local section = tab:Section({
				Title = title,
				Icon = if latest then "tag" else "clock",
				IconColor = if latest then "accent" else nil,
				Style = look.section,
				Badge = if latest then Strings.get("Latest") elseif update.Pinned then Strings.get("Pinned") else nil,
				Collapsed = not latest and settings.ExpandAll ~= true,
			})
			-- The section's own description starts 6 px left of the rows under it,
			-- so the date and summary are drawn here, lined up with the changes.
			if #subtitle > 0 then
				local line = Create.new("TextLabel", {
					Name = "Subtitle",
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					TextWrapped = true,
					TextSize = 12,
					TextXAlignment = Enum.TextXAlignment.Left,
					LayoutOrder = 0,
					Text = table.concat(subtitle, "  \u{2014}  "),
					Theme = { TextColor3 = "textMuted" },
					Parent = section.rows,
				})
				Create.padding(line, 0, 0, 0, 4)
				alignWithHeader(line, section)
			end
			if update.Image then
				section:Image({ Image = update.Image, Height = 120, Crop = true })
			end
			local entries = entriesOf(update)
			local counted = settings.Counts ~= false
			if counted then
				summarise(section, entries)
			end
			local byKind = {}
			for _, entry in entries do
				byKind[entry.Kind] = byKind[entry.Kind] or {}
				table.insert(byKind[entry.Kind], entry)
			end
			for _, kind in KINDS do
				if byKind[kind] then
					group(section, kind, byKind[kind], look.compact, counted)
				end
			end
			table.insert(log.sections, section)
		end
		apply()
		log.markUnseen()
	end

	-- A badge on the tab while the newest release has not been looked at.
	function log.markUnseen()
		local newest = log.updates[1]
		local version = newest and tostring(newest.Version or "")
		if version and version ~= "" and window.updateSeen ~= version and window.selected ~= tab then
			tab:SetBadge(Strings.get("New"))
		else
			tab:SetBadge(nil)
		end
	end
	tab.scope:add(window.TabChanged:Connect(function(selected)
		local newest = log.updates[1]
		if selected == tab and newest and newest.Version then
			window.updateSeen = tostring(newest.Version)
			window:savePreferences()
			tab:SetBadge(nil)
		end
	end))

	function log.add(update)
		if type(update) ~= "table" then
			error("AddUpdate expects a table: { Version, Title, Date, Entries }", 3)
		end
		log.order += 1
		local copy = table.clone(update)
		copy.order = log.order
		table.insert(log.updates, copy)
		log.redraw()
	end

	for _, update in settings.Updates or {} do
		log.order += 1
		local copy = table.clone(update)
		copy.order = log.order
		table.insert(log.updates, copy)
	end
	log.redraw()

	-- Popup = true also shows the newest release once, as a What's new card.
	if settings.Popup and log.updates[1] then
		local newest = log.updates[1]
		task.defer(function()
			if not window.scope.cleaned then
				local entries = {}
				for _, entry in entriesOf(newest) do
					table.insert(entries, entry)
				end
				pcall(Panels.changelog, window, { Version = newest.Version, Title = newest.Title and Strings.get("What's new: {title}", { title = newest.Title }), Entries = entries })
			end
		end)
	end
	return log
end

return UpdateLog
