local Create = require("../Core/Create")
local Effects = require("../Core/Effects")
local Env = require("../Core/Env")
local Motion = require("../Core/Motion")
local Row = require("./Row")
local Strings = require("../Core/Strings")
local Styles = require("../Core/Styles")
local Theme = require("../Core/Theme")

local CONFIRM_WINDOW = 3
local WHITE = Color3.new(1, 1, 1)

local Buttons = {}

-- Several buttons side by side in one row, sharing its width: Save / Load,
-- Accept / Decline. Each is at least as wide as its words, so when they
-- can't all fit the row wraps onto a second line instead of clipping. Options: Buttons = { { Title, Icon, Variant, Callback } },
-- Title (optional, shown above them). Each Variant is a Button look; the
-- "Row" look falls back to Outline.
function Buttons.new(container, options)
	local row = Row.new(container, options, { bare = options.Title == nil })
	local handle, scope = row.handle, row.scope
	local holder = Create.new("Frame", {
		Name = "Buttons",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 3,
		Parent = row.content,
	})
	Create.list(holder, "Horizontal", 8, { Wraps = true })
	handle.Buttons = {}
	-- Equal = true: every button as wide as the widest, so two rows line up.
	local inners, sized = {}, {}

	for index, spec in options.Buttons or {} do
		local look = Styles.get("Button", spec.Variant or spec.Style)
		if not look or look.row then
			look = Styles.get("Button", if index == 1 then "Filled" else "Outline")
		end
		-- Color = a brand colour: a solid fill with white words in every theme.
		local brand = if typeof(spec.Color) == "Color3" then spec.Color else nil
		local button = Create.new("TextButton", {
			Name = "Button",
			Size = UDim2.fromOffset(0, 36),
			LayoutOrder = index,
			BackgroundColor3 = brand,
			BackgroundTransparency = if brand then 0 else look.fillTransparency or 0,
			Theme = if brand then nil else { BackgroundColor3 = look.fill },
			Parent = holder,
		}, { Create.new("UIFlexItem", { FlexMode = Enum.UIFlexMode.Grow }) })
		Create.corner(8, button)
		if look.stroke and not brand then
			Create.stroke(look.stroke, button)
		end
		local inner = Create.new("Frame", {
			Name = "Inner",
			Size = UDim2.fromScale(0, 1),
			AutomaticSize = Enum.AutomaticSize.X,
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromScale(0.5, 0),
			ZIndex = 3,
			Parent = button,
		})
		Create.list(inner, "Horizontal", 6)
		if spec.Icon then
			local picture = Create.icon(spec.Icon, if brand then 18 else 15, look.text, inner)
			if brand then
				Theme.unbind(picture, "ImageColor3")
				picture.ImageColor3 = WHITE
			end
		end
		local words = Create.new("TextLabel", {
			Name = "Label",
			Size = UDim2.fromScale(0, 1),
			AutomaticSize = Enum.AutomaticSize.X,
			Text = tostring(spec.Title or ""),
			Weight = "medium",
			TextSize = 13,
			LayoutOrder = 1,
			Theme = { TextColor3 = look.text },
			Parent = inner,
		})
		if brand then
			Theme.unbind(words, "TextColor3")
			words.TextColor3 = WHITE
		end
		-- The button's base width is its content plus padding; Grow then
		-- shares out whatever room the line has left.
		inners[index], sized[index] = inner, button
		local function fit()
			local widest = inner.AbsoluteSize.X
			if options.Equal then
				for _, other in inners do
					widest = math.max(widest, other.AbsoluteSize.X)
				end
			end
			for at, other in sized do
				if options.Equal or at == index then
					other.Size = UDim2.fromOffset((if options.Equal then widest else inner.AbsoluteSize.X) + 28, 36)
				end
			end
		end
		scope:connect(inner:GetPropertyChangedSignal("AbsoluteSize"), fit)
		fit()
		local function paint(hovered)
			if brand then
				Motion.tween(button, "fast", { BackgroundColor3 = if hovered then brand:Lerp(WHITE, 0.14) else brand })
				return
			end
			local role = if hovered then look.hover else look.fill
			Theme.bind(button, "BackgroundColor3", role, true)
			Motion.tween(button, "fast", {
				BackgroundColor3 = Theme.color(role),
				BackgroundTransparency = if hovered then look.hoverTransparency or look.fillTransparency or 0 else look.fillTransparency or 0,
			})
		end
		scope:connect(button.MouseEnter, function()
			paint(true)
		end)
		scope:connect(button.MouseLeave, function()
			paint(false)
		end)
		-- Confirm = true: the first press only asks for a second one.
		local words, armed = inner:FindFirstChild("Label"), 0
		local function disarm()
			armed = 0
			words.Text = tostring(spec.Title or "")
		end
		scope:connect(button.Activated, function()
			if spec.Confirm and armed == 0 then
				armed = os.clock()
				local mine = armed
				words.Text = Strings.get("Press again to confirm")
				task.delay(CONFIRM_WINDOW, function()
					if armed == mine and not scope.cleaned then
						disarm()
					end
				end)
				return
			end
			disarm()
			handle.Changed:Fire(spec.Title)
			Env.call(tostring(spec.Title), spec.Callback)
		end)
		Effects.apply(scope, button, spec.Effect or row.window.styles.ButtonEffect or row.window.buttonEffect, 8)
		handle.Buttons[index] = button
	end

	local words = {}
	for _, spec in options.Buttons or {} do
		table.insert(words, tostring(spec.Title or ""))
	end
	handle.SearchExtra = table.concat(words, " ")
	handle.SearchText = string.lower((options.Title or "") .. " " .. handle.SearchExtra)
	return handle
end

return Buttons
