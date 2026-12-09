-- Names carried over from other hub libraries. Someone who writes
-- Tab:CreateToggle({ Name = "Fly", CurrentValue = true }) from habit, and an
-- AI model does this often, still gets a working hub: the call and its
-- options are read as Halcyon's own, and with Debug on a line says what
-- Halcyon calls each one. None of these names are documented or typed; they
-- are a net, and Halcyon's own names always win where both are given.

local Keybind = require("./Keybind")
local Schema = require("../Core/Schema")

local Compat = {}

-- What follows Create or Add in another library, where it is not the kind.
local KINDS = {
	Textbox = "Input",
	TextBox = "Input",
	Bind = "Keybind",
	KeyPicker = "Keybind",
	Colorpicker = "ColorPicker",
	Colourpicker = "ColorPicker",
	ColourPicker = "ColorPicker",
}

-- Another library's option name, and Halcyon's. One applies only where the
-- control has no option of that name itself: a Banner's Text stays its Text.
local OPTIONS = {
	Name = "Title",
	Text = "Title",
	CurrentValue = "Default",
	CurrentOption = "Default",
	CurrentKeybind = "Default",
	Options = "Values",
	MultipleOptions = "Multi",
	Increment = "Step",
	ValueName = "Suffix",
	PlaceholderText = "Placeholder",
	Func = "Callback",
}

local function note(what, theirs, ours)
	Schema.warn(`{what}: "{theirs}" is "{ours}" in Halcyon.`)
end

-- `options` with carried-over names replaced. `own` is the control's own
-- option table from the schema; the hub's table is never changed.
function Compat.options(kind, options, own)
	if type(options) ~= "table" then
		return options
	end
	local what = `{kind} "{tostring(options.Title or options.Name or options.Text or "")}"`
	local result = options
	local function put(theirs, ours, value)
		if result == options then
			result = table.clone(options)
		end
		result[theirs] = nil
		if result[ours] == nil then
			result[ours] = value
		end
		note(what, theirs, ours)
	end
	local function accepts(key)
		return Schema.shared[key] ~= nil or (own ~= nil and own[key] ~= nil)
	end

	for theirs, ours in OPTIONS do
		if options[theirs] ~= nil and not accepts(theirs) then
			put(theirs, ours, options[theirs])
		end
	end
	if kind == "Slider" then
		-- Halcyon's Range is a boolean (two thumbs); elsewhere it is { min, max }.
		local range = options.Range
		if type(range) == "table" and type(range[1]) == "number" and type(range[2]) == "number" then
			put("Range", "Min", range[1])
			result.Max = if options.Max == nil then range[2] else options.Max
		end
		-- Rounding counts decimals: 1 means steps of 0.1.
		if type(options.Rounding) == "number" then
			put("Rounding", "Step", 10 ^ -math.max(options.Rounding, 0))
		end
	elseif kind == "Keybind" then
		if options.HoldToInteract ~= nil or options.Hold ~= nil then
			local hold = options.HoldToInteract == true or options.Hold == true
			put(if options.HoldToInteract ~= nil then "HoldToInteract" else "Hold", "Mode", if hold then "Hold" else nil)
		end
		-- "Q" names a key. "Ctrl+F" is Halcyon's own way to write a
		-- combination and is left for the key chip to read.
		local text = result.Default
		local named = if type(text) == "string" and not string.find(text, "+", 1, true) then Keybind.keyFromName(text) else nil
		if named then
			result = if result == options then table.clone(options) else result
			result.Default = named
		end
	elseif kind == "ColorPicker" and typeof(options.Color) == "Color3" then
		put("Color", "Default", options.Color)
	elseif kind == "Dropdown" then
		local values, default = result.Values, result.Default
		if type(values) == "table" then
			-- A single choice written as a one-item list, or as a position.
			if type(default) == "table" and result.Multi ~= true then
				result = if result == options then table.clone(options) else result
				result.Default = default[1]
			elseif type(default) == "number" and values[default] ~= nil and table.find(values, default) == nil then
				result = if result == options then table.clone(options) else result
				result.Default = values[default]
			end
		end
	end
	return result
end

-- The arguments of a carried-over call as one options value.
--   ("Id", { ... })       the id becomes the Flag
--   ("Text", function)    a button with its callback
--   ("Title", "Content")  a paragraph
local function gather(kind, first, second)
	if type(first) == "string" and type(second) == "table" then
		local options = table.clone(second)
		if options.Flag == nil then
			options.Flag = first
		end
		return options
	elseif type(first) == "string" and type(second) == "function" then
		return { Title = first, Callback = second }
	elseif kind == "Paragraph" and type(first) == "string" and type(second) == "string" then
		return { Title = first, Content = second }
	end
	return first
end

-- Gives a container class Create<Kind> and Add<Kind> for every kind. A
-- control made this way on a tab goes into the section last made with
-- CreateSection, which is where those libraries would draw it.
function Compat.controls(class, kinds)
	local names = {}
	for _, kind in kinds do
		names[kind] = kind
	end
	for theirs, kind in KINDS do
		names[theirs] = kind
	end
	for theirs, kind in names do
		for _, verb in { "Create", "Add" } do
			local name = verb .. theirs
			if class[name] == nil then
				class[name] = function(self, first, second)
					Schema.warn(`{name} is :{kind}(options) in Halcyon.`)
					local target = self
					local open = self.carriedSection
					if open and not open.scope.cleaned then
						target = open
					end
					return target[kind](target, gather(kind, first, second))
				end
			end
		end
	end
end

local function named(first, second, extra)
	local options = if type(first) == "table" then table.clone(first) else { Title = first, Icon = second }
	if options.Title == nil then
		options.Title = options.Name or options.Text
	end
	options.Name, options.Text = nil, nil
	for key, value in extra or {} do
		options[key] = value
	end
	return options
end

-- CreateSection and the other names for a section, on the Tab class.
function Compat.sections(Tab)
	local function make(name, extra)
		Tab[name] = function(self, first)
			Schema.warn(`{name} is :Section(options) in Halcyon.`)
			local section = self:Section(named(first, nil, extra))
			self.carriedSection = section
			return section
		end
	end
	make("CreateSection")
	make("AddSection")
	make("AddGroupbox")
	make("AddLeftGroupbox", { Side = "Left" })
	make("AddRightGroupbox", { Side = "Right" })
end

-- CreateTab and the other names for a tab, on the Window class.
function Compat.tabs(Window)
	for _, name in { "CreateTab", "AddTab", "MakeTab" } do
		Window[name] = function(self, first, second)
			Schema.warn(`{name} is :Tab(options) in Halcyon.`)
			return self:Tab(named(first, second))
		end
	end
end

-- CreateWindow's options: Name for Title, and KeySystem = true, which in
-- Halcyon is a table of settings and with no keys has nothing to ask for.
function Compat.window(options)
	if options.Name == nil and options.KeySystem ~= true then
		return options
	end
	local result = table.clone(options)
	if result.Name ~= nil then
		note("CreateWindow", "Name", "Title")
		result.Title = if result.Title == nil then result.Name else result.Title
		result.Name = nil
	end
	if result.KeySystem == true then
		Schema.warn("CreateWindow: KeySystem = true has no keys to ask for.")
		result.KeySystem = nil
	end
	return result
end

return Compat
