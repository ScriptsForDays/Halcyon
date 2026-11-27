-- Run in a Studio play session: require this as a ModuleScript and call it with
-- the library. It builds every element in every look, drives their methods, and
-- reports what the headless tests can't see: engine errors and broken layout.

local LogService = game:GetService("LogService")
local Players = game:GetService("Players")

-- Rows of these kinds are a line or two tall; anything taller has gone wrong.
local SHORT_KINDS = {
	Button = 130, Toggle = 130, Slider = 130, Input = 130, Keybind = 130, Segmented = 130,
	Stepper = 130, Rating = 130, Progress = 130, Status = 130, Countdown = 130, Label = 130,
	Link = 130, MenuButton = 130, Dropdown = 200, ColorPicker = 130, DatePicker = 130, Knob = 160,
}

local function variants(Halcyon: any)
	local list: { any } = {}
	local function add(kind: string, label: string, options: { [string]: any })
		options.Title = options.Title or `{kind} {label}`
		table.insert(list, { kind = kind, label = label, options = options })
	end
	local function noop() end
	for _, look in Halcyon:GetStyles("Toggle") do
		add("Toggle", look, { Style = look })
	end
	add("Toggle", "addons", { Keybind = { Default = Enum.KeyCode.F }, Color = { Default = Color3.new(1, 0, 0) }, Description = "With a key and a colour" })
	for _, look in Halcyon:GetStyles("Button") do
		add("Button", look, { Variant = look, Callback = noop })
	end
	for _, effect in { "Sweep", "Ripple", "Lift", "Glow", "Press", "Fill", "None" } do
		add("Button", "effect " .. effect, { Variant = "Filled", Effect = effect, Callback = noop })
	end
	add("Button", "hold row", { Hold = 1, Callback = noop })
	add("Button", "hold filled", { Variant = "Danger", Hold = 1, Callback = noop })
	add("Button", "extras", { Confirm = true, ShowDone = true, Keybind = Enum.KeyCode.G, Callback = noop })
	add("Buttons", "three", { Buttons = { { Title = "Save" }, { Title = "Load" }, { Title = "Delete", Variant = "Danger" } } })
	for _, look in Halcyon:GetStyles("Slider") do
		add("Slider", look, { Style = look, Min = 0, Max = 10, Default = 4 })
	end
	add("Slider", "range", { Range = true, Min = 0, Max = 100, Default = { 20, 60 } })
	add("Slider", "stacked", { Stacked = true, Min = 0, Max = 10, Default = 5, Suffix = " studs" })
	local choices = { "Head", "Torso", "Left arm", "Right arm" }
	for _, look in Halcyon:GetStyles("Dropdown") do
		add("Dropdown", look, { Style = look, Values = choices, Default = "Head" })
	end
	add("Dropdown", "multi search", { Values = choices, Multi = true, Searchable = true, Default = { "Head" } })
	add("Dropdown", "players", { Players = true })
	add("Radio", "list", { Values = choices, Default = "Head" })
	add("Checklist", "all", { Values = choices, SelectAll = true })
	add("Chips", "multi", { Values = choices, Multi = true })
	add("Tiles", "grid", { Values = choices, Columns = 2 })
	add("Segmented", "three", { Values = { "Low", "Medium", "High" }, Default = "Medium" })
	for _, look in Halcyon:GetStyles("Input") do
		add("Input", look, { Style = look, Placeholder = "Type here" })
	end
	add("Input", "lines", { MultiLine = true, Lines = 3 })
	add("Input", "password", { Password = true, Clearable = true })
	add("Input", "number", { Numeric = true, Min = 0, Max = 100, Counter = true, MaxLength = 3 })
	for _, look in Halcyon:GetStyles("Keybind") do
		add("Keybind", look, { Style = look, Default = Enum.KeyCode.H })
	end
	add("Keybind", "combo", { Modifiers = true, ModePicker = true, Default = "Ctrl+J" })
	add("ColorPicker", "alpha", { Alpha = true, Default = Color3.new(0, 0.5, 1) })
	add("DatePicker", "time", { Time = true })
	add("Stepper", "drag", { Min = 0, Max = 20, Default = 5, Drag = true })
	add("Rating", "five", { Max = 5, Default = 3 })
	add("Progress", "half", { Value = 50, Max = 100 })
	add("Status", "pulse", { Status = "Running", Kind = "success", Pulse = true })
	add("Countdown", "minute", { Seconds = 60 })
	add("Table", "sortable", { Columns = { "Name", "Score" }, Rows = { { "Ash", 4 } :: { any }, { "Birch", 9 } :: { any } }, Sortable = true })
	add("Accordion", "open", { Content = "Hidden words, shown while open.", Open = true })
	add("Paragraph", "buttons", { Content = "A paragraph with two buttons under it.", Buttons = { { Title = "One" }, { Title = "Two" } } })
	for _, look in Halcyon:GetStyles("Label") do
		add("Label", look, { Style = look })
	end
	add("Divider", "plain", {})
	add("Space", "gap", { Height = 12 })
	add("Code", "snippet", { Code = "print('hello')" })
	add("Image", "icon", { Image = "star", Height = 80 })
	add("Link", "url", { Url = "https://example.com" })
	add("MenuButton", "actions", { Text = "Actions", Items = { { Title = "Copy" }, { Title = "Paste" } } })
	add("List", "reorder", { Values = choices, Reorder = true, Search = true })
	add("Tags", "words", { Default = { "alpha" }, Suggestions = { "beta" } })
	add("PlayerList", "self", { ShowSelf = true, Search = true, Actions = { { Title = "View", Callback = noop } } })
	for _, look in Halcyon:GetStyles("Stat") do
		add("Stat", look, { Style = look, Value = 128, Unit = "ms", Change = "+4" })
	end
	add("Stats", "four", { Columns = 4, Items = { { Title = "FPS", Value = 60, Key = "fps" }, { Title = "Ping", Value = 20, Key = "ping" } } })
	for _, look in Halcyon:GetStyles("Graph") do
		add("Graph", look, { Style = look, Values = { 1, 4, 2, 8, 5 } })
	end
	add("Log", "lines", { Height = 120 })
	add("Banner", "button", { Text = "A banner with a button.", Button = { Title = "Open" } })
	add("Viewport", "character", { Character = true, Height = 160 })
	add("Gauge", "dial", { Value = 60, Max = 100 })
	add("Knob", "dial", { Min = 0, Max = 10, Default = 3 })
	for _, chart in { "Donut", "Pie", "Line", "Bars" } do
		local options = { Type = chart, Height = 160 }
		if chart == "Donut" or chart == "Pie" then
			options.Items = { { Name = "Coins", Value = 6 }, { Name = "Gems", Value = 3 } }
		else
			options.Series = { { Name = "Coins", Values = { 1, 3, 2 } } }
			options.Labels = { "Mon", "Tue", "Wed" }
		end
		add("Chart", chart, options)
	end
	add("ItemGrid", "items", { Items = { { Title = "Sword", Rarity = "Rare", Count = 2 } :: any, { Title = "Shield" } }, Search = true })
	add("Waypoints", "saved", { Default = { { Name = "Spawn", CFrame = CFrame.new(0, 5, 0) } } })
	return list
end

local function shownText(label)
	return (label:IsA("TextLabel") or label:IsA("TextButton")) and label.Text ~= "" and label.TextTransparency < 1
end

local function visibleWithin(instance, root)
	while instance and instance ~= root do
		if instance:IsA("GuiObject") and not instance.Visible then
			return false
		end
		instance = instance.Parent
	end
	return true
end

-- Clipping ancestors hide overflow on purpose (scrollers, fills, effects).
local function clippedBy(instance, root)
	local parent = instance.Parent
	while parent and parent ~= root do
		if parent:IsA("GuiObject") and parent.ClipsDescendants then
			return true
		end
		parent = parent.Parent
	end
	return false
end

local function audit(report, built, width)
	for _, entry in built do
		local frame = entry.handle.Frame
		if frame and frame.Parent and frame.Visible and frame.AbsoluteSize.Y > 0 then
			local name = `[{width}] {entry.kind} {entry.label}`
			-- With a mouse and default spacing, a bare switch row is 44 px.
			if width == "wide" and entry.kind == "Toggle" and entry.label == "Switch" and math.abs(frame.AbsoluteSize.Y - 44) > 1 then
				report(`{name}: a plain row is {math.floor(frame.AbsoluteSize.Y)} px, not 44`)
			end
			local limit = SHORT_KINDS[entry.kind]
			if limit and frame.AbsoluteSize.Y > limit then
				report(`{name}: row is {math.floor(frame.AbsoluteSize.Y)} px tall`)
			end
			local right = frame.AbsolutePosition.X + frame.AbsoluteSize.X
			local cut, spilled
			for _, child in frame:GetDescendants() do
				if child:IsA("GuiObject") and visibleWithin(child, frame) then
					if not cut and shownText(child) and not child.TextFits and child.TextTruncate == Enum.TextTruncate.None then
						cut = `{name}: text cut off in {child.Name} "{string.sub(child.Text, 1, 30)}"`
					end
					local over = child.AbsolutePosition.X + child.AbsoluteSize.X - right
					if not spilled and over > 4 and not clippedBy(child, frame) and (shownText(child) or child.BackgroundTransparency < 1) then
						spilled = `{name}: {child.Name} sticks out {math.floor(over)} px to the right`
					end
				end
			end
			if cut then
				report(cut)
			end
			if spilled then
				report(spilled)
			end
		end
	end
end

-- The Home tab draws its own rows, so it is checked as a whole page.
local function auditHome(report, window, tab, width)
	window:SelectTab(tab)
	task.wait(0.6)
	local page = tab.page
	local right = page.AbsolutePosition.X + page.AbsoluteSize.X
	for _, child in page:GetDescendants() do
		if child:IsA("GuiObject") and visibleWithin(child, page) and shownText(child) then
			if not child.TextFits and child.TextTruncate == Enum.TextTruncate.None then
				report(`[{width}] Home: text cut off "{string.sub(child.Text, 1, 40)}"`)
			end
			local over = child.AbsolutePosition.X + child.AbsoluteSize.X - right
			if over > 4 then
				report(`[{width}] Home: "{string.sub(child.Text, 1, 40)}" sticks out {math.floor(over)} px`)
			end
		end
	end
end

-- A lock badge hugs its words; one much wider than them is being stretched.
local function auditLocks(report, window, built, tabs)
	window.lockShimmer = true
	for _, tab in tabs do
		window:SelectTab(tab)
		local here = {}
		for _, entry in built do
			if entry.tab == tab and entry.handle.Lock then
				entry.handle:Lock("VIP")
				table.insert(here, entry)
			end
		end
		task.wait(0.5)
		for _, entry in here do
			local badge = entry.handle.Frame:FindFirstChild("Lock", true)
			local words = badge and badge:FindFirstChild("Badge")
			if words and badge.Visible and badge.AbsoluteSize.X > words.AbsoluteSize.X + 8 and words.AbsoluteSize.X > 24 then
				report(`{entry.kind} {entry.label}: lock badge {math.floor(badge.AbsoluteSize.X)} px wide around {math.floor(words.AbsoluteSize.X)} px of words`)
			end
			entry.handle:Unlock()
		end
	end
end

return function(Halcyon)
	local findings: { string }, errors: { string }, seen: { [string]: boolean } = {}, {}, {}
	local function report(line)
		table.insert(findings, line)
	end
	local stage = "start"
	local logged = LogService.MessageOut:Connect(function(message, kind)
		if (kind == Enum.MessageType.MessageError or kind == Enum.MessageType.MessageWarning) and not seen[message] then
			seen[message] = true
			table.insert(errors, `during {stage}: {message}`)
		end
	end)
	local function try(what, action)
		stage = what
		local ok, problem = pcall(action)
		if not ok then
			report(`{what} failed: {problem}`)
		end
		return ok
	end

	local window = Halcyon:CreateWindow({ Title = "Sweep", Folder = "Sweep", SavePreferences = false, Size = Vector2.new(740, 500) })
	local built, tabs, sections = {}, {}, {}
	for _, variant in variants(Halcyon) do
		local tab = tabs[variant.kind]
		if not tab then
			tab = window:Tab({ Title = variant.kind, Icon = "star" })
			tabs[variant.kind] = tab
			sections[variant.kind] = tab:Section({ Title = variant.kind })
		end
		local section = sections[variant.kind]
		try(`build {variant.kind} {variant.label}`, function()
			local handle = section[variant.kind](section, variant.options)
			table.insert(built, { handle = handle, kind = variant.kind, label = variant.label, tab = tab })
		end)
	end
	local home
	try("build Home", function()
		home = window:Home({ Discord = "https://discord.gg/example" })
	end)
	task.wait(1)
	if home then
		auditHome(report, window, home, "wide")
	end

	local function auditEveryTab(width)
		for _, tab in tabs do
			window:SelectTab(tab)
			task.wait(0.25)
			local here = {}
			for _, entry in built do
				if entry.tab == tab then
					table.insert(here, entry)
				end
			end
			stage = `showing {tab.Title}`
			audit(report, here, width)
		end
	end
	auditEveryTab("wide")

	for _, entry in built do
		local handle, name = entry.handle, `{entry.kind} {entry.label}`
		local function call(method, ...)
			if handle[method] then
				local arguments = table.pack(...)
				try(`{name} :{method}`, function()
					handle[method](handle, table.unpack(arguments, 1, arguments.n))
				end)
			end
		end
		if handle.Get and handle.Set then
			try(`{name} Set(Get())`, function()
				handle:Set(handle:Get())
			end)
		end
		call("SetTitle", `Renamed {name}`)
		call("SetDescription", "A description long enough to wrap onto a second line inside a narrow column.")
		call("SetDisabled", true)
		call("SetDisabled", false)
		call("Lock", "Premium")
		call("Unlock")
		call("SetVisible", false)
		call("SetVisible", true)
		if entry.kind == "Button" then
			call("Press")
			call("SetLoading", true, "Working")
			call("SetLoading", false)
		elseif entry.kind == "Log" then
			call("Add", "A line")
			call("Add", "A warning", "warn")
		end
	end
	task.wait(0.5)
	try("lock badges", function()
		auditLocks(report, window, built, tabs)
	end)

	local themeBefore = Halcyon:GetTheme()
	for _, theme in Halcyon:GetThemes() do
		try(`theme {theme}`, function()
			Halcyon:SetTheme(theme)
		end)
	end
	Halcyon:SetTheme(themeBefore)
	try("reduced motion", function()
		window:SetReducedMotion(true)
		window:SetReducedMotion(false)
	end)
	for _, style in { "Rail", "Top", "Dock", "Sidebar" } do
		try(`tab style {style}`, function()
			window:SetTabStyle(style)
			task.wait(0.2)
		end)
	end
	try("search", function()
		window:Search("Toggle")
		task.wait(0.3)
		window:Search("")
	end)
	for _, style in Halcyon:GetStyles("Notification") do
		try(`notice {style}`, function()
			window:Notify({ Title = style, Content = "A notice.", Style = style, Duration = 1 })
		end)
	end
	try("settings tab", function()
		window:SettingsTab()
	end)
	try("minimise", function()
		window:Minimize(true)
		task.wait(0.4)
		window:Minimize(false)
		task.wait(0.4)
	end)
	try("hide and show", function()
		window:Hide()
		task.wait(0.4)
		window:Show()
		task.wait(0.4)
	end)

	try("narrow window", function()
		window.size = Vector2.new(360, 560)
		window:layout()
		task.wait(0.6)
		auditEveryTab("narrow")
		if home then
			auditHome(report, window, home, "narrow")
		end
	end)

	stage = "unload"
	try("unload", function()
		window:Unload()
	end)
	task.wait(1)
	local leftover = Players.LocalPlayer.PlayerGui:FindFirstChild("Halcyon")
	if leftover then
		report(`after unload {#leftover:GetDescendants()} instances are still under PlayerGui.Halcyon`)
	end
	logged:Disconnect()

	return `built {#built} elements\n== layout and method findings ({#findings})\n{table.concat(findings, "\n")}\n== engine errors and warnings ({#errors})\n{table.concat(errors, "\n")}`
end
