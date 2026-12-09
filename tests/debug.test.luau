-- Debug = true points at option names and looks Halcyon doesn't know, once
-- each, and stays quiet otherwise.

local function warningsWith(text)
	local count = 0
	for _, line in Stub.warnings do
		if string.find(line, text, 1, true) then
			count += 1
		end
	end
	return count
end

-- Off by default: a typo is ignored silently, as before.
local quiet = Halcyon:CreateWindow({ Title = "Quiet", Folder = "DebugQuiet", SavePreferences = false })
quiet:Tab({ Title = "Farm" }):Toggle({ Title = "Fly", Defualt = true })
Stub.flush()
Stub.equal(warningsWith("Defualt"), 0, "no debug warnings unless asked")
quiet:Unload()

local window = Halcyon:CreateWindow({ Title = "Debug", Folder = "DebugHub", SavePreferences = false, Debug = true, Sizee = Vector2.new(1, 1) })
Stub.flush()
Stub.equal(warningsWith('unknown option "Sizee", did you mean "Size"?'), 1, "a misspelt window option is named with a guess")

local tab = window:Tab({ Title = "Farm", Icno = "user" })
Stub.equal(warningsWith('Tab "Farm": unknown option "Icno"'), 1, "tabs are checked")
local section = tab:Section({ Title = "Main", Sid = "Right" })
Stub.equal(warningsWith('Section "Main": unknown option "Sid"'), 1, "sections are checked")

section:Toggle({ Title = "Fly", Defualt = true })
Stub.equal(warningsWith('Toggle "Fly": unknown option "Defualt", did you mean "Default"?'), 1, "elements are checked")
section:Toggle({ Title = "Fly", Defualt = true })
Stub.equal(warningsWith('unknown option "Defualt"'), 1, "each warning prints once")
section:Slider({ Title = "Speed", Min = 0, Max = 10, Default = 5, Suffix = " st", Flag = "Speed" })
Stub.equal(warningsWith('Slider "Speed"'), 0, "correct options raise nothing")
section:Toggle({ Title = "Glow", Style = "Glo" })
Stub.equal(warningsWith('Toggle look "Glo" doesn\'t exist; did you mean "Glow"?'), 1, "a misspelt look is named with a guess")
section:Toggle({ Title = "Made up", Teleport = true })
Stub.equal(warningsWith('unknown option "Teleport"; Halcyon ignores it.'), 1, "an invented option says it is ignored")
window:Notify({ Title = "Hi", Duraton = 3 })
Stub.equal(warningsWith('Notify "Hi": unknown option "Duraton"'), 1, "notices are checked")
Halcyon:SetTheme("Midnite")
Stub.equal(warningsWith('Theme "Midnite" does not exist'), 1, "an unknown theme is reported")
window:Unload()
Halcyon:SetDebug(false)
Halcyon:SetTheme("Midnight")

-- A known option given a word it doesn't take is named too, with the words
-- it does take.
local words = Halcyon:CreateWindow({ Title = "Words", Folder = "DebugWords", SavePreferences = false, Debug = true, Density = "Compat", Motion = "Fast" })
Stub.flush()
Stub.equal(warningsWith('Density = "Compat" is not one of Compact, Default, Spacious; did you mean "Compact"?'), 1, "a misspelt Density is named with a guess")
Stub.equal(warningsWith('Motion = "Fast" is not one of Snappy, Smooth, Bouncy, Off'), 1, "a Motion style that doesn't exist is named")
local wordTab = words:Tab({ Title = "Farm" })
wordTab:Section({ Title = "Coins", Side = "right" })
Stub.equal(warningsWith('Side = "right" is not one of Left, Right; did you mean "Right"?'), 1, "a section's Side is checked")
wordTab:Keybind({ Title = "Dash", Mode = "Tap" })
Stub.equal(warningsWith('Mode = "Tap" is not one of Press, Toggle, Hold'), 1, "a control's own words are checked")
words:Notify({ Title = "Saved", Kind = "ok" })
Stub.equal(warningsWith('Kind = "ok" is not one of info, success, warning, danger'), 1, "a notice's Kind is checked")
words:Unload()

-- The lists Debug checks against are the ones the library uses.
local Internal = Halcyon.Internal
local function same(list, other)
	return table.concat(list, ",") == table.concat(other, ",")
end
Stub.check(same(Internal.Schema.oneOf.window.Radius, Internal.Tokens.Radius), "the Radius words match the tokens")
Stub.check(same(Internal.Schema.oneOf.window.Density, Internal.Tokens.Density), "the Density words match the tokens")
Stub.check(same(Internal.Schema.oneOf.window.TextSize, Internal.Tokens.TextSize), "the TextSize words match the tokens")
for _, style in Internal.Schema.oneOf.window.Motion do
	Internal.Motion.setStyle(style)
	Stub.equal(Internal.Motion.style, style, `Motion has the style {style}`)
end
Internal.Motion.setStyle(nil)
