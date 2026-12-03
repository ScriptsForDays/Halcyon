-- Outlines follow the Radius setting: under Sharp, an outline's corner sits
-- just inside the card's corner, as it does at the default setting.
local window = Halcyon:CreateWindow({ Title = "Outlines", Folder = "Outlines", SavePreferences = false })
Stub.flush()

local function innerCorner(notice)
	local outline = Stub.byName(notice.card, "Arc")
	local shape = Stub.find(outline, function(instance)
		return instance.Name == "Shape"
	end)
	return shape:FindFirstChildOfClass("UICorner").CornerRadius.Offset
end

local function cardCorner(notice)
	return notice.card:FindFirstChildOfClass("UICorner").CornerRadius.Offset
end

window:SetPersonal("Radius", "Sharp")
local sharp = window:Notify({ Title = "Sharp", Countdown = "Edge", Duration = 60 })
Stub.flush()
Stub.equal(innerCorner(sharp), cardCorner(sharp) - 2, "under Sharp the outline's inner corner is the card's corner less its width")
Stub.check(cardCorner(sharp) <= 3, "and the card itself is square-ish")

window:SetPersonal("Radius", "Default")
Stub.equal(innerCorner(sharp), 10, "back at Default the same outline is round again")
Stub.equal(cardCorner(sharp), 12, "and so is its card")

window:SetPersonal("Radius", "Sharp")
Stub.equal(innerCorner(sharp), cardCorner(sharp) - 2, "changing Radius while it is shown re-cuts the outline")

-- A compact notice is a pill: Sharp makes it 3 px, and its outline follows.
local function cornerOf(instance)
	local corner = instance:FindFirstChildOfClass("UICorner")
	return corner.CornerRadius.Scale, corner.CornerRadius.Offset
end
window:SetPersonal("Radius", "Sharp")
local pill = window:Notify({ Title = "Compact", Style = "Compact", Countdown = "Edge", Duration = 600 })
Stub.flush()
local pillShape = Stub.find(Stub.byName(pill.card, "Arc"), function(instance)
	return instance.Name == "Shape"
end)
local _, pillCardOffset = cornerOf(pill.card)
local shapeScale, shapeOffset = cornerOf(pillShape)
Stub.equal(pillCardOffset, 3, "under Sharp a compact card is 3 px")
Stub.equal(shapeScale, 0, "and its outline is not a circle")
Stub.equal(shapeOffset, 1, "its outline sits inside that corner by the stroke's width")
window:SetPersonal("Radius", "Default")
local cardScale = cornerOf(pill.card)
local outlineScale = cornerOf(pillShape)
Stub.equal(cardScale, 1, "at Default a compact card is a full pill")
Stub.equal(outlineScale, 1, "and so is its outline")

window:Unload()
