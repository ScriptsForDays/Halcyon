-- What the window is drawn on: its shadow, fill, backdrop image and moving
-- background. Window.luau copies these methods onto every window.

local Background = require("../Core/Background")
local Create = require("../Core/Create")
local Icons = require("../Core/Icons")
local Styles = require("../Core/Styles")
local Theme = require("../Core/Theme")

local Surface = {}

-- The window's surface (kind "Window").
--   transparency  how much of the game shows through the window
--   sheen         a soft light across the top, for glass
--   gradient      the background runs into a hint of the accent
--   image         the hub's BackgroundImage fills the window
Styles.register("Window", "Solid", {})
Styles.register("Window", "Glass", { transparency = 0.14, sheen = true, edge = "text", edgeTransparency = 0.82 })
Styles.register("Window", "Gradient", { gradient = true })
Styles.register("Window", "Image", { image = true })

-- A blurred rounded square, the same image asset WindUI stretches around
-- its window. It is sliced 99 px in from each edge.
local SHADOW_IMAGE = "rbxassetid://8992230677"
local SHADOW_SPREAD = 50
-- A soft drop shadow under the window: one nine-slice image, stretched
-- around the window's edges. `Shadow = false` leaves it out;
-- `ShadowTransparency` and `ShadowImage` adjust it.
function Surface:buildShadow()
	local root, scope, options = self.root, self.scope, self.options
	local shadow = Create.new("Frame", { Name = "Shadow", AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 0, Parent = self.gui })
	scope:add(shadow)
	local scale = Create.new("UIScale", { Scale = self.scale, Parent = shadow })
	Create.new("ImageLabel", {
		Name = "Image",
		Size = UDim2.new(1, SHADOW_SPREAD * 2, 1, SHADOW_SPREAD * 2),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 6),
		Image = options.ShadowImage or SHADOW_IMAGE,
		ImageColor3 = Color3.new(0, 0, 0),
		ImageTransparency = math.clamp(tonumber(options.ShadowTransparency) or 0.5, 0, 1),
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(99, 99, 99, 99),
		Parent = shadow,
	})

	-- The window clips its contents, so the shadow is a sibling that copies
	-- its place, size, scale and visibility whenever one of them changes.
	local function follow()
		shadow.Size = root.Size
		shadow.Position = root.Position
		shadow.Visible = root.Visible and not self.shadowOff
		scale.Scale = self.uiScale.Scale
	end
	for _, property in { "Size", "Position", "Visible" } do
		scope:connect(root:GetPropertyChangedSignal(property), follow)
	end
	scope:connect(self.uiScale:GetPropertyChangedSignal("Scale"), follow)
	follow()
	self.shadow = shadow
end

-- The window's surface: solid, glass, a gradient or the hub's image, and
-- how see-through it is. Transparency (0 to 0.6) overrides the look's own.
function Surface:buildSurface()
	local look = Styles.pick("Window", nil, self)
	local root, options = self.root, self.options
	self.surfaceLook = look
	if look.edge then
		local stroke = root:FindFirstChildOfClass("UIStroke")
		Theme.bind(stroke, "Color", look.edge)
		stroke.Transparency = look.edgeTransparency or 0
	end
	if look.sheen then
		Create.new("Frame", {
			Name = "Sheen",
			Size = UDim2.new(1, 0, 0, 140),
			ZIndex = 0,
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0.94,
			Parent = root,
		}, {
			Create.new("UIGradient", {
				Rotation = 90,
				Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) }),
			}),
		})
	end
	if look.gradient then
		local gradient = Create.new("UIGradient", { Rotation = 35, Parent = root })
		local function tint()
			local base = Theme.color("background")
			gradient.Color = ColorSequence.new(base:Lerp(Theme.color("accent"), 0.1), base)
		end
		tint()
		-- The gradient multiplies a white fill, so the window's own colour is white.
		Theme.unbind(root, "BackgroundColor3")
		root.BackgroundColor3 = Color3.new(1, 1, 1)
		self.scope:connect(Theme.Changed, tint)
	end
	if look.image or options.BackgroundImage then
		local image = Create.new("ImageLabel", {
			Name = "Backdrop",
			Size = UDim2.fromScale(1, 1),
			ZIndex = 0,
			ScaleType = Enum.ScaleType.Crop,
			-- The page colour lies over the picture so text stays readable.
			ImageTransparency = math.clamp(tonumber(options.BackgroundImageTransparency) or 0.75, 0, 1),
			Parent = root,
		})
		Create.corner(12, image)
		Icons.apply(image, options.BackgroundImage)
		self.backdrop = image
	end
	self:SetTransparency(tonumber(options.Transparency) or look.transparency or 0)
	if options.Background then
		self:SetBackground(options.Background)
	end
end

-- A moving background behind the window's content (see Core/Background);
-- nil or false removes it.
function Surface:SetBackground(spec)
	if self.movingBackground then
		self.movingBackground.Destroy()
		self.movingBackground = nil
	end
	-- How much of the background shows through solid section cards.
	local seeThrough = if type(spec) == "table" and tonumber(spec.SeeThrough) then tonumber(spec.SeeThrough) else 0.35
	self.cardSeeThrough = if spec then math.clamp(seeThrough, 0, 0.6) else 0
	local places = table.clone(self.tabs)
	for _, page in self.subPages do
		table.insert(places, page)
	end
	for _, place in places do
		for _, section in place.sections do
			section:applySeeThrough()
		end
	end
	local controller = Background.new(self.root, spec, {
		Intensity = 0.75,
		Radius = 12,
		Vignette = true,
		Scale = function()
			return self.scale
		end,
	})
	if not controller then
		return
	end
	self.movingBackground = controller
	-- Paused while the window is hidden.
	local connection = self.root:GetPropertyChangedSignal("Visible"):Connect(function()
		controller.SetVisible(self.root.Visible)
	end)
	local destroy = controller.Destroy
	function controller.Destroy()
		connection:Disconnect()
		destroy()
	end
	self.scope:add(controller.Destroy)
end

-- How much of the game shows through the window, 0 (solid) to 0.6.
function Surface:SetTransparency(value)
	self.transparency = math.clamp(tonumber(value) or 0, 0, 0.6)
	self.root.BackgroundTransparency = self.transparency
	return self.transparency
end

return Surface
