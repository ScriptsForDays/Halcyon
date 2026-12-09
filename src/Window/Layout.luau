-- The sizes of the window's navigation layouts and the places a minimised
-- window can go, shared by the parts of the window that lay it out.

local Styles = require("../Core/Styles")

local LANES = { Sidebar = 196, Rail = 60 }
local STRIPS = { Top = 46, Dock = 58 }
-- Where a minimised window goes: its own top bar, a pill carrying its
-- title, or the round open button.
local MINIMIZE = { Topbar = true, Pill = true, Chip = true }
for _, name in { "Sidebar", "Rail", "Top", "Dock" } do
	Styles.register("Navigation", name, { lane = LANES[name], strip = STRIPS[name] })
end
for _, name in { "Topbar", "Pill", "Chip" } do
	Styles.register("Minimize", name, {})
end

return { LANES = LANES, STRIPS = STRIPS, MINIMIZE = MINIMIZE }
