-- Buttons. The look comes from the style registry (kind "Button"): "Row"
-- makes the whole row the button, with a mark on the right; the others draw
-- a full-width button.
--
-- Options beyond the row's own: Variant or Style (the look), Icon (inside a
-- drawn button), TrailingIcon (the row look's mark), Effect (Sweep, Ripple,
-- Lift, Glow, Press, Fill or None), Hold (seconds to hold before it runs),
-- Confirm (true or the wording of a second press that confirms), ShowDone
-- (a brief tick, or a cross if the Callback failed).

local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")

local Create = require("../Core/Create")
local Effects = require("../Core/Effects")
local Icons = require("../Core/Icons")
local Motion = require("../Core/Motion")
local Row = require("./Row")
local Strings = require("../Core/Strings")
local Styles = require("../Core/Styles")
local Theme = require("../Core/Theme")
local Keybind = require("./Keybind")

local CONFIRM_WINDOW = 3
local FLASH = 1.2
-- The presses that activate a selected button without a pointer.
local SELECT_KEYS = {
	[Enum.KeyCode.ButtonA] = true,
	[Enum.KeyCode.Return] = true,
	[Enum.KeyCode.KeypadEnter] = true,
}

-- fill, hover, text: theme roles. fillTransparency: for tinted looks.
-- stroke: an outline role. gradient: the fill runs into accentHover.
Styles.register("Button", "Row", { row = true })
Styles.register("Button", "Filled", { fill = "accent", hover = "accentHover", text = "onAccent" })
Styles.register("Button", "Outline", { fill = "raised", hover = "hover", text = "text", stroke = "stroke" })
Styles.register("Button", "Danger", { fill = "danger", hover = "danger", text = "onAccent" })
Styles.register("Button", "Soft", { fill = "accent", fillTransparency = 0.82, hover = "accent", hoverTransparency = 0.72, text = "accent" })
Styles.register("Button", "Ghost", { fill = "hover", fillTransparency = 1, hover = "hover", hoverTransparency = 0, text = "text" })
Styles.register("Button", "Gradient", { fill = "accent", hover = "accentHover", text = "onAccent", gradient = true })
Styles.register("Button", "Success", { fill = "success", hover = "success", text = "onAccent" })

local Button = {}

-- Selection can outlive the window or tab that held it, so a gamepad press only
-- counts while the button is on screen. A popped-out section stays on screen
-- with the hub hidden, which is why this walks the parents.
local function onScreen(instance)
	while instance do
		if (instance:IsA("GuiObject") and not instance.Visible) or (instance.ClassName == "ScreenGui" and not instance.Enabled) then
			return false
		end
		instance = instance.Parent
	end
	return true
end

function Button.new(container, options)
	local look = Styles.pick("Button", options.Variant or options.Style, container.window)
	local row, handle, target, label, indicator
	local title = options.Title or ""

	if look.row then
		row = Row.new(container, options, { button = true })
		handle, target, label = row.handle, row.frame, row.title
		indicator = Create.icon(options.TrailingIcon or "chevron-right", 16, "textMuted", row.slot)
		row.onHover(function(active)
			Theme.bind(indicator, "ImageColor3", if active then "accent" else "textMuted")
		end)
	else
		row = Row.new(container, options, { bare = true })
		handle = row.handle
		target = Create.new("TextButton", {
			Name = "Button",
			Size = UDim2.new(1, 0, 0, 36),
			BackgroundTransparency = look.fillTransparency or 0,
			Theme = { BackgroundColor3 = look.fill },
			Parent = row.content,
		})
		Create.corner(8, target)
		if look.stroke then
			Create.stroke(look.stroke, target)
		end
		if look.gradient then
			-- The gradient tints a white-based fill, so the colour comes from the
			-- gradient's own keypoints, kept in step with the theme.
			local gradient = Create.new("UIGradient", { Rotation = 20, Parent = target })
			local function tint()
				gradient.Color = ColorSequence.new(Theme.color("accent"), Theme.color("accentHover"))
			end
			tint()
			row.scope:connect(Theme.Changed, tint)
		end
		local inner = Create.new("Frame", {
			Name = "Inner",
			Size = UDim2.fromScale(0, 1),
			AutomaticSize = Enum.AutomaticSize.X,
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromScale(0.5, 0),
			ZIndex = 3,
			Parent = target,
		})
		Create.list(inner, "Horizontal", 8)
		indicator = Create.icon(options.Icon or "check", 16, look.text, inner)
		indicator.Visible = options.Icon ~= nil
		label = Create.new("TextLabel", {
			Name = "Label",
			Size = UDim2.fromScale(0, 1),
			AutomaticSize = Enum.AutomaticSize.X,
			Text = title,
			Weight = "medium",
			TextTruncate = Enum.TextTruncate.AtEnd,
			LayoutOrder = 2,
			Theme = { TextColor3 = look.text },
			Parent = inner,
		})
		-- Centred with its icon, but never wider than the button: a longer
		-- title (another language) is cut at the end instead of spilling out.
		local limit = Create.new("UISizeConstraint", { Parent = label })
		local function fitLabel()
			local scale = math.max(if row.window then row.window.scale or 1 else 1, 0.01)
			local room = target.AbsoluteSize.X / scale - 24 - (if indicator.Visible then 24 else 0)
			limit.MaxSize = Vector2.new(math.max(room, 24), math.huge)
		end
		row.scope:connect(target:GetPropertyChangedSignal("AbsoluteSize"), fitLabel)
		fitLabel()
		local function paint(hovered)
			local role = if hovered then look.hover else look.fill
			Theme.bind(target, "BackgroundColor3", role, true)
			Motion.tween(target, "fast", {
				BackgroundColor3 = Theme.color(role),
				BackgroundTransparency = if hovered then look.hoverTransparency or look.fillTransparency or 0 else look.fillTransparency or 0,
			})
		end
		row.scope:connect(target.MouseEnter, function()
			paint(true)
		end)
		row.scope:connect(target.MouseLeave, function()
			paint(false)
		end)
		Effects.apply(row.scope, target, options.Effect or row.window.styles.ButtonEffect or row.window.buttonEffect, 8)
	end

	-- The spinner stands where the indicator icon is while the button is busy.
	local spinner = Effects.spinner(row.scope, indicator.Parent, 14, if look.row then "accent" else look.text)
	spinner.frame.LayoutOrder = indicator.LayoutOrder
	local busy, armed, flashing = false, false, 0
	local resting = { icon = if look.row then options.TrailingIcon or "chevron-right" else options.Icon, visible = indicator.Visible }

	local function setText(text)
		if label then
			label.Text = text
		end
	end

	-- Shows a tick or cross for a moment, then the button's own state again.
	local function flash(ok)
		flashing += 1
		local mine = flashing
		Icons.apply(indicator, if ok then "check" else "x")
		Theme.bind(indicator, "ImageColor3", if ok then "success" else "danger")
		indicator.Visible = true
		task.delay(FLASH, function()
			if mine ~= flashing or row.scope.cleaned then
				return
			end
			indicator.Visible = resting.visible
			if resting.icon then
				Icons.apply(indicator, resting.icon)
			end
			Theme.bind(indicator, "ImageColor3", if look.row then "textMuted" else look.text)
		end)
	end

	local function run()
		if busy then
			return
		end
		if options.ShowDone then
			handle.Changed:Fire()
			row.run(options.Callback, flash)
		else
			row.fire()
		end
	end

	-- A first press arms the button and changes its wording; a second within
	-- three seconds runs it.
	local confirmText = if type(options.Confirm) == "string" then options.Confirm else Strings.get("Press again to confirm")
	local function activate()
		if busy then
			return
		end
		if options.Confirm and not armed then
			armed = true
			setText(confirmText)
			task.delay(CONFIRM_WINDOW, function()
				if armed and not row.scope.cleaned then
					armed = false
					setText(handle.Title)
				end
			end)
			return
		end
		if armed then
			armed = false
			setText(handle.Title)
		end
		run()
	end

	local hold = if options.Hold == true then 1 elseif type(options.Hold) == "number" then options.Hold else nil
	local startHold, endHold
	if hold then
		-- Holding fills the button; letting go early empties it again.
		local bar = Create.new("Frame", {
			Name = "Hold",
			Size = UDim2.fromScale(0, 1),
			BackgroundTransparency = 0.7,
			Theme = { BackgroundColor3 = if look.row then "accent" else "text" },
			Parent = Effects.layer(target, 8),
		})
		-- One hold at a time, owned by whatever started it ("pointer", "select"
		-- or "key"), so moving the mouse cannot cancel a gamepad's hold.
		local holding, holder = 0, nil
		local function stopHold()
			holding += 1
			holder = nil
			Motion.tween(bar, "fast", { Size = UDim2.fromScale(0, 1) })
		end
		startHold = function(source)
			if holder or busy or handle:IsLocked() then
				return
			end
			holding += 1
			holder = source
			local mine = holding
			bar.Size = UDim2.fromScale(0, 1)
			Motion.tween(bar, TweenInfo.new(hold, Enum.EasingStyle.Linear), { Size = UDim2.fromScale(1, 1) })
			task.delay(hold, function()
				if mine == holding and not row.scope.cleaned then
					stopHold()
					if not handle:IsLocked() and (source ~= "select" or onScreen(target)) then
						run()
					end
				end
			end)
		end
		endHold = function(source)
			if holder == source then
				stopHold()
			end
		end

		local function isPointer(input)
			local kind = input.UserInputType
			return kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch
		end
		row.scope:connect(target.InputBegan, function(input)
			if isPointer(input) then
				startHold("pointer")
			end
		end)
		row.scope:connect(target.InputEnded, function(input)
			if isPointer(input) then
				endHold("pointer")
			end
		end)
		row.scope:connect(target.MouseLeave, function()
			endHold("pointer")
		end)

		-- Gamepad and keyboard act on the selected button. Studio reports Enter on
		-- it as already processed, so that flag is not checked.
		row.scope:connect(UserInputService.InputBegan, function(input)
			if SELECT_KEYS[input.KeyCode] and GuiService.SelectedObject == target and onScreen(target) then
				startHold("select")
			end
		end)
		row.scope:connect(UserInputService.InputEnded, function(input)
			if SELECT_KEYS[input.KeyCode] then
				endHold("select")
			end
		end)
		row.scope:connect(GuiService:GetPropertyChangedSignal("SelectedObject"), function()
			if GuiService.SelectedObject ~= target then
				endHold("select")
			end
		end)
	else
		row.scope:connect(target.Activated, activate)
	end

	function handle:SetTitle(text)
		self.Title = text
		armed = false
		setText(text)
		self.SearchText = string.lower(text)
	end

	-- While loading, presses are ignored and a spinner turns; `text`
	-- optionally replaces the wording until loading ends.
	function handle:SetLoading(loading, text)
		busy = loading == true
		if busy then
			spinner.start()
			indicator.Visible = false
			if text then
				setText(text)
			end
		else
			spinner.stop()
			indicator.Visible = resting.visible
			setText(self.Title)
		end
	end

	function handle:IsLoading()
		return busy
	end

	-- A callback that yields shows the spinner until it returns, unless the
	-- hub is already driving SetLoading itself.
	local ownLoading = false
	function row.busy(on)
		if on and not busy then
			ownLoading = true
			handle:SetLoading(true)
		elseif not on and ownLoading then
			ownLoading = false
			handle:SetLoading(false)
		end
	end

	function handle:Press()
		run()
	end

	-- Keybind = Enum.KeyCode.X or { Default, Flag, Modifiers }: a key chip on
	-- the row; the key presses the button, or holds it when Hold is set.
	if options.Keybind then
		local settings = if typeof(options.Keybind) == "EnumItem" then { Default = options.Keybind } else options.Keybind
		local problem = row.window:checkFlag(settings.Flag)
		if problem then
			handle:Destroy()
			error(problem, 4)
		end
		handle.Keybind = Keybind.control(row, { Default = settings.Default, Mode = "Press", Modifiers = settings.Modifiers }, function(pressed)
			if hold then
				if pressed then
					startHold("key")
				else
					endHold("key")
				end
			elseif pressed then
				activate()
			end
		end)
		row.window:claimFlag(settings.Flag, handle.Keybind, row.scope)
	end

	return handle
end

return Button
