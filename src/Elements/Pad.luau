local Create = require("../Core/Create")
local Drag = require("../Core/Drag")
local Hairline = require("../Core/Hairline")
local Motion = require("../Core/Motion")
local Row = require("./Row")

-- How the dot travels to a value set from code or by a press away from it:
-- quick, and without swinging past, as on a slider.
local GLIDE = { response = 0.22, damping = 1 }
local DOT = 14
local HOVERED, HELD = 1.15, 1.3

local Pad = {}

local function pair(value, fallback)
	if typeof(value) == "Vector2" then
		return value.X, value.Y
	elseif type(value) == "number" then
		return value, value
	end
	return fallback, fallback
end

-- Two numbers picked together by moving a dot in a box: an aim offset, a
-- position on a map, a crosshair's place. Right and up are the larger values.
-- Options: Min and Max (a number for both axes or a Vector2), Step, Default
-- (a Vector2; the middle when left out), Height, Suffix, Live (false runs
-- the Callback only when a drag ends). The value is a Vector2.
function Pad.new(container, options)
	local row = Row.new(container, options)
	local handle, scope = row.handle, row.scope
	local minX, minY = pair(options.Min, -1)
	local maxX, maxY = pair(options.Max, 1)
	local step = if type(options.Step) == "number" and options.Step > 0 then options.Step else nil
	local suffix = options.Suffix or ""

	local readout = Create.new("TextLabel", {
		Name = "Value",
		Size = UDim2.fromOffset(0, row.reach),
		AutomaticSize = Enum.AutomaticSize.X,
		TextSize = 13,
		Theme = { TextColor3 = "textMuted" },
		Parent = row.slot,
	})

	local box = Create.new("TextButton", {
		Name = "Pad",
		Size = UDim2.new(1, 0, 0, math.clamp(tonumber(options.Height) or 120, 72, 320)),
		ClipsDescendants = true,
		Theme = { BackgroundColor3 = row.controlRole },
		Parent = row.belowTitle(),
	})
	Create.corner(8, box)
	Create.stroke("stroke", box)
	-- The dot's centre can reach every edge without the dot leaving the box.
	local field = Create.new("Frame", {
		Name = "Field",
		Size = UDim2.new(1, -DOT, 1, -DOT),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Parent = box,
	})
	-- Lines through zero when zero is inside the range, else through the middle.
	local function share(value, low, high)
		return (value - low) / math.max(high - low, 1e-9)
	end
	local zeroX = if minX < 0 and maxX > 0 then share(0, minX, maxX) else 0.5
	local zeroY = if minY < 0 and maxY > 0 then 1 - share(0, minY, maxY) else 0.5
	Hairline.new("Y", "stroke", { Name = "AxisY", Size = UDim2.fromScale(0, 1), Position = UDim2.fromScale(zeroX, 0), Parent = field })
	Hairline.new("X", "stroke", { Name = "AxisX", Size = UDim2.fromScale(1, 0), Position = UDim2.fromScale(0, zeroY), Parent = field })

	local dot = Create.new("Frame", {
		Name = "Dot",
		Size = UDim2.fromOffset(DOT, DOT),
		AnchorPoint = Vector2.new(0.5, 0.5),
		ZIndex = 2,
		Theme = { BackgroundColor3 = "accent" },
		Parent = field,
	})
	Create.corner(-1, dot)
	Create.new("UIStroke", { Thickness = 2, Theme = { Color = "onAccent" }, Parent = dot })
	local swell = Create.new("UIScale", { Parent = dot })

	local function snap(value, low, high)
		value = math.clamp(tonumber(value) or low, low, high)
		if step then
			value = math.clamp(low + math.round((value - low) / step) * step, low, high)
		end
		return value
	end
	local function label(value)
		-- Enough decimals for the step, and no trailing noise from the maths.
		local places = if step and step < 1 then math.clamp(math.ceil(-math.log10(step)), 1, 4) elseif step then 0 else 2
		return string.format("%." .. places .. "f", value)
	end

	local valueX, valueY = 0, 0
	local shownX, shownY = 0.5, 0.5
	local function place()
		dot.Position = UDim2.fromScale(shownX, shownY)
	end
	local glideX = scope:add(Motion.follow(0.5, function(at)
		shownX = at
		place()
	end, GLIDE))
	local glideY = scope:add(Motion.follow(0.5, function(at)
		shownY = at
		place()
	end, GLIDE))

	-- Stores a snapped pair and reports whether it changed.
	local function store(x, y, glide)
		x, y = snap(x, minX, maxX), snap(y, minY, maxY)
		local changed = x ~= valueX or y ~= valueY
		valueX, valueY = x, y
		local atX, atY = share(x, minX, maxX), 1 - share(y, minY, maxY)
		if glide then
			glideX:to(atX)
			glideY:to(atY)
		else
			glideX:snap(atX)
			glideY:snap(atY)
		end
		readout.Text = `{label(x)}{suffix}, {label(y)}{suffix}`
		return changed
	end

	function handle:Get()
		return Vector2.new(valueX, valueY)
	end

	-- Takes a Vector2, or the { x, y } list a config holds.
	function handle:Set(value)
		if typeof(value) == "Vector2" then
			store(value.X, value.Y, true)
		elseif type(value) == "table" then
			store(value[1], value[2], true)
		end
		row.fire(self:Get())
	end

	function handle:Encode()
		return { valueX, valueY }
	end

	local hovering, holding, pressStarted, pending = false, false, false, false
	local function swellDot()
		Motion.spring(swell, "Scale", if holding then HELD elseif hovering then HOVERED else 1, GLIDE)
	end
	scope:connect(box.MouseEnter, function()
		hovering = true
		swellDot()
	end)
	scope:connect(box.MouseLeave, function()
		hovering = false
		swellDot()
	end)
	Drag.track(scope, box, function()
		holding, pressStarted = true, true
		swellDot()
		return true
	end, function() end, function()
		holding = false
		swellDot()
	end)
	Drag.area(scope, box, function(x, y)
		-- Only the press itself glides; every move after it is the pointer's.
		local glide = pressStarted
		pressStarted = false
		local changed = store(minX + x * (maxX - minX), maxY - y * (maxY - minY), glide)
		if changed then
			if options.Live == false then
				pending = true
			else
				row.fire(handle:Get())
			end
		end
	end, function()
		if pending then
			pending = false
			row.fire(handle:Get())
		end
	end, field)

	-- The default is only shown, as on a slider: writing it to the game on
	-- creation could overwrite a value the game set itself.
	local default = options.Default
	if typeof(default) == "Vector2" then
		store(default.X, default.Y, false)
	else
		store((minX + maxX) / 2, (minY + maxY) / 2, false)
	end
	return handle
end

return Pad
