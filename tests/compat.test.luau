-- Names carried over from other hub libraries. A model or a developer who
-- writes CreateToggle({ Name, CurrentValue }) from habit still gets a working
-- hub, and Debug says what Halcyon calls each thing.

-- Rayfield's shapes.
local window = Halcyon:CreateWindow({ Name = "Carried over", Folder = "CompatHub", SavePreferences = false, KeySystem = true, Debug = true })
Stub.check(window ~= nil, "KeySystem = true with no keys builds the window and asks for nothing")
Stub.equal(window.Title, "Carried over", "Name on the window is read as Title")

local tab = window:CreateTab("Player", "user")
Stub.equal(tab.Title, "Player", "CreateTab takes a name and an icon")
local section = tab:CreateSection("Movement")
Stub.equal(section.Title, "Movement", "CreateSection takes a name")

local fired
local fly = tab:CreateToggle({
	Name = "Fly",
	CurrentValue = true,
	Flag = "fly",
	Callback = function(on)
		fired = on
	end,
})
Stub.flush()
Stub.equal(fly.Title, "Fly", "Name on a control is read as Title")
Stub.equal(fly:Get(), true, "CurrentValue is read as Default")
Stub.equal(fired, true, "and the callback still runs for a control that starts on")
Stub.check(fly.Frame:IsDescendantOf(section.root), "a control made on the tab after CreateSection sits in that section")

local speed = tab:CreateSlider({ Name = "Walk speed", Range = { 16, 120 }, Increment = 4, CurrentValue = 32, Suffix = "studs" })
Stub.equal(speed:Get(), 32, "a slider reads CurrentValue")
speed:Set(500)
Stub.equal(speed:Get(), 120, "Range = { min, max } sets both ends")
speed:Set(21)
Stub.equal(speed:Get(), 20, "Increment is read as Step")

local team = tab:CreateDropdown({ Name = "Team", Options = { "Red", "Blue" }, CurrentOption = "Blue" })
Stub.equal(team:Get(), "Blue", "Options and CurrentOption are read as Values and Default")
local many = tab:CreateDropdown({ Name = "Targets", Options = { "Red", "Blue", "Green" }, CurrentOption = { "Red", "Green" }, MultipleOptions = true })
Stub.equal(#many:Get(), 2, "MultipleOptions is read as Multi")

local bind = tab:CreateKeybind({ Name = "Dash", CurrentKeybind = "Q", HoldToInteract = true })
Stub.equal(bind:Get(), Enum.KeyCode.Q, "a key given by name becomes its KeyCode")

local pressed = 0
local button = tab:CreateButton({
	Name = "Rejoin",
	Callback = function()
		pressed += 1
	end,
})
Stub.click(button.Frame)
Stub.equal(pressed, 1, "CreateButton builds a button that works")
Stub.check(tab:CreateLabel("Signed in") ~= nil, "CreateLabel takes its text")
Stub.check(tab:CreateParagraph({ Title = "About", Content = "Made for testing." }) ~= nil, "CreateParagraph builds a paragraph")

-- Under Debug each carried-over name is explained once.
local function warned(text)
	for _, message in Stub.warnings do
		if string.find(message, text, 1, true) then
			return true
		end
	end
	return false
end
Stub.check(warned('"CurrentValue"') and warned('"Default"'), "Debug says CurrentValue is Default here")
Stub.check(warned("CreateToggle") and warned(":Toggle("), "Debug says CreateToggle is Toggle here")
Stub.check(not warned('unknown option "Name"'), "a carried-over name is not also reported as unknown")
window:Unload()

-- Orion's shapes.
window = Halcyon:MakeWindow({ Name = "Orion style", Folder = "CompatOrion", SavePreferences = false })
tab = window:MakeTab({ Name = "Movement", Icon = "home" })
Stub.equal(tab.Title, "Movement", "MakeWindow and MakeTab work")
local jump = tab:AddToggle({ Name = "Infinite jump", Default = true })
Stub.equal(jump:Get(), true, "AddToggle builds a toggle")
local power = tab:AddSlider({ Name = "Jump power", Min = 50, Max = 200, Default = 80, Increment = 5, ValueName = "power" })
Stub.equal(power:Get(), 80, "AddSlider reads Min, Max and Default as they are")
Stub.check(tab:AddTextbox({ Name = "Player name", Default = "builderman", TextDisappear = false }) ~= nil, "AddTextbox builds an input")
Stub.check(tab:AddBind({ Name = "Sprint", Default = Enum.KeyCode.LeftShift, Hold = true }) ~= nil, "AddBind builds a key chip")
Stub.check(tab:AddColorpicker({ Name = "Tracer", Default = Color3.new(1, 0, 0) }) ~= nil, "AddColorpicker builds a colour picker")
Stub.check(tab:AddParagraph("Notice", "Keys reset daily.") ~= nil, "AddParagraph takes a title and its text")
window:Unload()

-- Fluent's and Linoria's shapes: an id first, then the options.
window = Halcyon:CreateWindow({ Title = "Id first", Folder = "CompatIds", SavePreferences = false })
tab = window:AddTab({ Title = "Combat", Icon = "sword" })
local box = tab:AddLeftGroupbox("Aim")
Stub.equal(box.Title, "Aim", "AddLeftGroupbox makes a section")
local aim = box:AddToggle("AimAssist", { Text = "Aim assist", Default = false })
Stub.equal(aim.Title, "Aim assist", "Text is read as Title where the control has no Text of its own")
Stub.equal(window.Flags.AimAssist, aim, "the id in front becomes the Flag")
local fov = box:AddSlider("Fov", { Text = "Field of view", Min = 30, Max = 120, Default = 70, Rounding = 1 })
fov:Set(70.26)
Stub.equal(fov:Get(), 70.3, "Rounding is read as a step of that many decimals")
local mode = box:AddDropdown("Mode", { Text = "Target", Values = { "Head", "Torso" }, Default = 1 })
Stub.equal(mode:Get(), "Head", "a Default given as a position picks that value")
local ran = false
box:AddButton("Reset aim", function()
	ran = true
end)
Stub.click(Stub.byText(box.root, "Reset aim"))
Stub.equal(ran, true, "AddButton takes its text and a function")
Stub.check(box:AddDivider() ~= nil and box:AddLabel("Hold to aim") ~= nil, "AddDivider and AddLabel work")

-- Halcyon's own names are untouched: Text stays Text where a control has one.
local banner = box:Banner({ Title = "Event", Text = "Double coins today" })
Stub.check(Stub.byText(banner.Frame, "Double coins today") ~= nil, "a real Text option is not taken for a Title")

-- A notice handle works with a dot or a colon.
local notice = window:Notify({ Title = "Saving", Content = "One moment", Duration = 0 })
local okDot = pcall(function()
	notice.SetContent("Saved")
end)
local okColon = pcall(function()
	notice:SetContent("Saved again")
end)
Stub.check(okDot and okColon, "a notice's methods take a dot or a colon")
notice.Dismiss()
window:Unload()
