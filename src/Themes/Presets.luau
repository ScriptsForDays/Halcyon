-- Presets: a coordinated set of looks in one option.
--
--   Halcyon:CreateWindow({ Title = "Hub", Preset = "Glass" })
--
-- A preset only fills in what the hub did not set itself, so
-- `Preset = "Glass", Styles = { Toggle = "Checkbox" }` keeps the checkbox.

local Presets = {
	order = {
		"Classic",
		"Minimal",
		"Glass",
		"Neon",
		"Compact",
		"Carbon",
		"Soft",
		"Brutal",
		"Terminal",
		"Ink",
		"Bubble",
		"Mac",
		"Overlay",
		"Paper",
		"Couch",
	},
	list = {
		-- Halcyon's own default look.
		Classic = {},
		-- Quiet: flat sections, thin controls, no button effects.
		Minimal = {
			Radius = "Soft",
			SectionStyle = "Flat",
			ButtonEffect = "None",
			Styles = { Toggle = "Slim", Slider = "Thin", TabIndicator = "Underline", Input = "Underline" },
		},
		-- Translucent panels, round corners and soft glows.
		Glass = {
			Radius = "Round",
			WindowStyle = "Glass",
			SectionStyle = "Glass",
			ButtonEffect = "Glow",
			Styles = { Toggle = "Large", TabIndicator = "Pill", Button = "Soft" },
		},
		-- Accent edges, glowing switches and a gradient window.
		Neon = {
			WindowStyle = "Gradient",
			SectionStyle = "Accent",
			ButtonEffect = "Sweep",
			Styles = { Toggle = "Glow", Slider = "Thick", TabIndicator = "Glow" },
		},
		-- Dense rows for hubs with a lot on each tab.
		Compact = {
			Density = "Compact",
			Radius = "Soft",
			SectionStyle = "Outlined",
			Styles = { Toggle = "Square", Slider = "Thin" },
		},
		-- The classic menu: dense, square, outlined boxes, ticks for
		-- switches, and nothing that takes its time.
		Carbon = {
			Density = "Compact",
			Radius = "Sharp",
			SectionStyle = "Outlined",
			ButtonEffect = "Press",
			Motion = "Snappy",
			Styles = { Toggle = "Checkbox", Slider = "Block", Button = "Outline", TabIndicator = "Bar", Input = "Underline" },
		},
		-- A desktop app: round, layered cards, large switches, a pill on
		-- the open tab.
		Soft = {
			Radius = "Round",
			SectionStyle = "Card",
			ButtonEffect = "Lift",
			Motion = "Smooth",
			Styles = { Toggle = "Large", Slider = "Handle", Button = "Soft", TabIndicator = "Pill" },
		},
		-- Flat colour, square corners, heavy outlines, filled buttons.
		Brutal = {
			Radius = "Sharp",
			Stroke = "Bold",
			SectionStyle = "Outlined",
			ButtonEffect = "Press",
			Motion = "Snappy",
			Styles = { Toggle = "Square", Slider = "Thick", Button = "Filled", TabIndicator = "Fill" },
		},
		-- A console: fixed-width type, square edges, ticks, the open tab
		-- named in the accent and nothing else.
		Terminal = {
			Font = Enum.Font.RobotoMono,
			Radius = "Sharp",
			Density = "Compact",
			SectionStyle = "Outlined",
			ButtonEffect = "None",
			Motion = "Snappy",
			Styles = { Toggle = "Checkbox", Slider = "Thin", Button = "Outline", TabIndicator = "Text", Input = "Underline" },
		},
		-- Outlines only: no filled cards or buttons, the accent kept for
		-- what is switched on.
		Ink = {
			Radius = "Soft",
			SectionStyle = "Outlined",
			ButtonEffect = "None",
			Styles = { Toggle = "Circle", Slider = "Thin", Button = "Outline", TabIndicator = "Underline", Input = "Underline" },
		},
		-- Round and roomy, with large switches and motion that bounces.
		Bubble = {
			Radius = "Round",
			Density = "Spacious",
			SectionStyle = "Card",
			ButtonEffect = "Press",
			Motion = "Bouncy",
			Styles = { Toggle = "Large", Slider = "Thick", Button = "Filled", TabIndicator = "Pill" },
		},
		-- Coloured dots for the window buttons, tabs along the top, round
		-- corners.
		Mac = {
			TopbarControls = "Mac",
			TabStyle = "Top",
			Radius = "Round",
			SectionStyle = "Card",
			ButtonEffect = "None",
			Motion = "Smooth",
			Styles = { Toggle = "Switch", Slider = "Handle", Button = "Soft", TabIndicator = "Fill" },
		},
		-- For a menu left open during play: see-through, an icon rail, no
		-- boxes round the sections.
		Overlay = {
			WindowStyle = "Glass",
			Transparency = 0.3,
			TabStyle = "Rail",
			Density = "Compact",
			SectionStyle = "Flat",
			Shadow = false,
			ButtonEffect = "None",
			Styles = { Toggle = "Slim", Slider = "Thin", Button = "Ghost", TabIndicator = "Dot" },
		},
		-- Light and quiet, with room between rows and no boxes.
		Paper = {
			Theme = "Latte",
			Radius = "Soft",
			Density = "Spacious",
			SectionStyle = "Flat",
			ButtonEffect = "None",
			Styles = { Toggle = "Switch", Slider = "Line", Button = "Outline", TabIndicator = "Underline" },
		},
		-- For a television and a gamepad: the largest text and the tallest
		-- rows.
		Couch = {
			Density = "Spacious",
			TextSize = "Larger",
			SectionStyle = "Card",
			FocusRing = true,
			Styles = { Toggle = "Large", Slider = "Thick", Button = "Filled", TabIndicator = "Fill" },
		},
	},
}

function Presets.names()
	return table.clone(Presets.order)
end

function Presets.register(name, preset)
	if type(name) ~= "string" or type(preset) ~= "table" then
		return false, "AddPreset expects a name and a table"
	end
	if not Presets.list[name] then
		table.insert(Presets.order, name)
	end
	Presets.list[name] = preset
	return true, nil
end

-- Returns the window options with the named preset filled in underneath.
-- The table passed in is not changed.
function Presets.apply(options)
	local preset = Presets.list[options.Preset]
	if not preset then
		return options
	end
	local merged = table.clone(options)
	for key, value in preset do
		if key == "Styles" then
			local styles = if type(options.Styles) == "table" then table.clone(options.Styles) else {}
			for kind, name in value do
				if styles[kind] == nil then
					styles[kind] = name
				end
			end
			merged.Styles = styles
		elseif merged[key] == nil then
			merged[key] = value
		end
	end
	return merged
end

return Presets
