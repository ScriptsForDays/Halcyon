# Reference

Every option in Halcyon 2.5.0. This page is generated from the library's own option schema by `tools/gen-api.mjs`; to change the wording, edit `tools/api-docs.luau`.

## CreateWindow

`Halcyon:CreateWindow(options)`.

| Option | Type | Default | What it does |
|---|---|---|---|
| `AccentGradient` | `boolean \| Color3` |  | Runs accent fills into a second colour: true picks one from the theme, a Color3 names it. |
| `Animations` | `boolean` | `true` | false applies every change at once, the same as Motion = "Off". |
| `Background` | `Background` |  | A moving background behind the content: a table with Kind, Colors, Speed, Intensity, Sheen and Vignette. |
| `BackgroundImage` | `Image` |  | A picture behind the window's contents, under a wash of the page colour. |
| `BackgroundImageTransparency` | `number` | `0.75` | How faint the background picture is, from 0 to 1. |
| `Blur` | `boolean \| number` | `false` | Blurs the game behind the open window. true uses size 12; a number from 1 to 56 sets it. |
| `ButtonEffect` | `string` | `"Sweep"` | Which finish drawn buttons play on hover and press. One of `Sweep`, `Ripple`, `Lift`, `Glow`, `Press`, `Fill`, `None`. |
| `Close` | `boolean` | `true` | false leaves the close button out of the top bar. |
| `CollapsedGroups` | `{ string }` |  | Names of the sidebar groups that start folded. The player's own folding is saved and wins. |
| `CollapsibleGroups` | `boolean` | `true` | false stops sidebar group headings from folding their tabs. |
| `Columns` | `number` |  | 1 keeps sections in a single column however wide the window is. Left out, a wide window uses two. |
| `CommandPalette` | `boolean` | `false` | Adds a search over every tab and row, opened with Ctrl and the PaletteKey. |
| `Configs` | `{ PerGame: (string \| boolean)? }` |  | PerGame = "Place" or "Universe" keeps configs and autoload apart for each place or each experience. |
| `ConfirmUnload` | `boolean` | `true` | false lets the Unload button remove the hub without asking first. |
| `Debug` | `boolean` | `false` | Warns once about each unknown option name, misspelt look and unknown theme. For building only. |
| `Density` | `string` | `"Default"` | How tightly rows and sections pack. One of `Compact`, `Default`, `Spacious`. |
| `DisplayOrder` | `number` | `2147483000` | The ScreenGui order, set high so the game's own screens never cover the window. |
| `Drag` | `boolean` | `true` | false stops the player moving the window by its top bar. |
| `Favourites` | `boolean` | `false` | Lets players star rows from their menu and adds a Favourites tab holding live copies. |
| `FocusRing` | `boolean` | `true` | false leaves out the accent ring that marks the control a gamepad or keyboard navigation has selected. |
| `Folder` | `string` |  | The save folder under Halcyon/ and the hub's identity: a second run replaces the first. Left out, the Title. |
| `Font` | `string \| Enum.Font \| Font` |  | The font for all text: a family content string, a Font or an Enum.Font. |
| `HeaderStyle` | `string` | `"Bar"` | Which header layout holds the title and logo. One of `Bar`, `Tall`, `Wordmark`, `Sidebar`. |
| `Icon` | `Image \| false` |  | The hub's icon in the top bar, on the open button and on the minimised pill. false for none. |
| `IconPack` | `string` | `"lucide"` | The pack an icon name without a "pack:" prefix is looked up in. |
| `KeySystem` | `{ [string]: any }` |  | Shows a key prompt before the window. CreateWindow yields, and returns nil if the player closes it. |
| `KeybindList` | `boolean \| { [string]: any }` | `false` | Adds the floating list of bound keys: true, or the table Window:KeybindList takes. |
| `Language` | `string` | `"en"` | The language of Halcyon's own text: a code such as "es", or "auto" for the player's Roblox language. |
| `LockHint` | `string` |  | The second line on a locked section's overlay for tier locks. Left out, there is none. |
| `LockShimmer` | `boolean` | `true` | false stops the light that crosses locked rows and sections every few seconds. |
| `LockText` | `string` | `"Requires {tier}"` | The wording on tier locks. "{tier}" becomes the tier's name. |
| `Logo` | `Image \| false \| { Image: Image?, Text: string?, Icon: Image?, Height: number?, Width: number? }` |  | The logo the Wordmark and Sidebar headers draw: an image, or { Image, Text, Icon, Height, Width }. false for none. |
| `Minimizable` | `boolean` | `true` | The older name for Minimize. |
| `Minimize` | `boolean` | `true` | false leaves the minimise button out of the top bar. |
| `MinimizeStyle` | `string` | `"Topbar"` | What the window folds down to when minimised. The player's saved choice wins. One of `Topbar`, `Pill`, `Chip`. |
| `Motion` | `string` | `"Smooth"` | How lively movement is across the hub. The player's and Roblox's reduced motion settings win. One of `Snappy`, `Smooth`, `Bouncy`, `Off`. |
| `NotificationCenter` | `boolean` | `false` | Adds a bell to the top bar that lists past notices. |
| `Notifications` | `{ [string]: any }` |  | Defaults for later notices: a table with Duration, Position, Progress, MaxVisible, Style, Sound, Countdown and Stack. |
| `OpenAnimation` | `string` | `"Rise"` | How the window arrives when it opens. One of `Rise`, `Pop`, `Zoom`, `Drop`, `Slide`, `Unroll`, `None`. |
| `OpenButton` | `boolean` | `false` | Shows a round button that reopens the hidden window. Touch screens always have it. |
| `PageTransition` | `string` | `"Rise"` | How a page arrives when its tab is opened. One of `Rise`, `Slide`, `None`. |
| `PaidLockHint` | `string` | `"Unlock with a paid key"` | The second line on a locked section's overlay for paid locks. |
| `PaidLockText` | `string` | `"Paid only"` | The wording on PaidOnly locks. |
| `PaidTier` | `string` | `"Paid"` | Which name in Tiers counts as paid. That tier and every one above it pass PaidOnly locks. |
| `PaletteKey` | `Enum.KeyCode` | `Enum.KeyCode.K` | The key pressed with Ctrl to open the command palette. |
| `Preset` | `string` |  | A named set of looks that fills in whatever the hub did not set itself. |
| `Profile` | `false \| { [string]: any }` |  | The player's profile card: false leaves it out, a table sets what it shows. Left out, it shows. |
| `Radius` | `string \| number` | `"Default"` | How round corners are: a name, or a number from 0 (square) to 2 that scales every corner. One of `Sharp`, `Soft`, `Default`, `Round`. |
| `Resizable` | `boolean` | `true` | The older name for Resize. |
| `Resize` | `boolean` | `true` | false leaves out the corner grip that resizes the window. Touch screens never have it. |
| `SafeStatusColors` | `boolean` | `false` | Swaps the success, warning and danger colours for ones colour-blind players can tell apart. |
| `SavePreferences` | `boolean` | `true` | false stops the player's interface choices being read from and written to settings.json. |
| `Scale` | `number` | `1` | The size of the whole interface, from 0.75 to 1.25. The player's saved scale wins. |
| `Search` | `boolean` | `true` | false leaves the search box out. |
| `SectionStyle` | `string` | `"Card"` | Which section look every section draws unless its tab or the section names another. One of `Card`, `Outlined`, `Flat`, `Glass`, `Accent`, `Inset`, `Header`, `Panel`. |
| `SettingsTab` | `boolean \| { [string]: any }` | `false` | Adds the ready-made Settings tab after the hub's own: true, or the table Window:SettingsTab takes. |
| `Shadow` | `boolean` | `true` | false leaves out the soft shadow under the window. |
| `ShadowImage` | `Image` |  | A nine-slice image that replaces the built-in shadow. |
| `ShadowTransparency` | `number` | `0.5` | How faint the shadow is, from 0 to 1. |
| `ShowErrors` | `boolean` | `true` | false stops a failing callback's reason from showing under its row. |
| `ShowVersion` | `boolean` | `true` | false hides the version tag beside the title. |
| `SidebarToggle` | `boolean` | `false` | Adds a top bar button that folds the sidebar down to the rail. |
| `SidebarWidth` | `number` | `196` | The sidebar's width in pixels, kept between 150 and 280. |
| `Size` | `Vector2` | `Vector2.new(740, 500)` | The window's size in pixels, as a Vector2 or an offset UDim2. Always fitted to the screen. |
| `SliderTooltipStyle` | `string` | `"Rounded"` | Which shape the value bubble over a dragged slider takes. One of `Rounded`, `Sharp`, `Pill`, `Plain`. |
| `SliderTooltips` | `boolean` | `true` | false stops sliders showing a value bubble while dragged; one slider's Tooltip can still differ. |
| `Snap` | `boolean` | `false` | Lines the window up with a screen edge or the centre line when it is dropped close to one. |
| `Strings` | `{ [string]: string }` |  | Replaces Halcyon's own wording, keyed by the English text. Placeholders such as {name} stay. |
| `Stroke` | `string \| number` | `"Default"` | How thick outlines are drawn: a name, or a number that multiplies them (0.5 to 4). One of `Default`, `Bold`. |
| `Styles` | `{ [string]: string }` |  | The look each kind of control draws by default, such as { Toggle = "Slim" }. Wins over the single look options. |
| `Subtitle` | `string` |  | A quieter line beside the title in the top bar. |
| `TabIndicator` | `string` | `"Bar"` | How the navigation marks the open tab. One of `Bar`, `Pill`, `Underline`, `Dot`, `Glow`, `Fill`, `Text`. |
| `TabReorder` | `boolean` | `false` | Lets players drag tabs into their own order, and pin them from the tab's menu. |
| `TabStyle` | `string` | `"Sidebar"` | Where the tab buttons sit. A narrow window uses the top strip; the player's saved choice wins. One of `Sidebar`, `Rail`, `Top`, `Dock`. |
| `TextSize` | `string` | `"Default"` | How large text is across the hub. One of `Default`, `Large`, `Larger`. |
| `Theme` | `string \| { [string]: any }` |  | The colour theme: a theme's name, or a palette table to register and use. The player's saved theme wins. |
| `Tier` | `string` |  | The player's tier when Tiers is given without a KeySystem. Left out, the first name in Tiers. |
| `Tiers` | `{ string }` |  | Tier names from lowest to highest, for hubs that decide the tier themselves instead of with a key prompt. |
| `Title` | `string` | `"Halcyon"` | The hub's name in the top bar. |
| `ToggleKey` | `Enum.KeyCode` | `Enum.KeyCode.RightShift` | The key that shows and hides the window. The player's saved key wins. |
| `ToggleOutline` | `boolean` | `true` | false stops toggles showing a ring around the switch while their row is hovered. |
| `ToggleOutlineColor` | `Color3` |  | The colour of the toggle hover ring. Left out, the theme's accent. |
| `ToggleThumb` | `string` | `"Circle"` | Which thumb shape switches draw. One of `Circle`, `Oval`, `Square`. |
| `Tooltips` | `boolean` | `true` | false turns off every hover tip on rows. |
| `TopbarControls` | `string` | `"Default"` | Which look the minimise and close buttons take. One of `Default`, `Mac`. |
| `TopbarImage` | `Image \| boolean` |  | A picture before the title in place of the icon. true uses the window's Icon. |
| `TopbarImageStyle` | `string` | `"Circle"` | Which frame the top bar picture sits in. One of `Circle`, `Rounded`, `Square`, `Squircle`, `Ring`, `Badge`. |
| `Translate` | `boolean \| { From: string?, Fixes: { [string]: { [string]: string } }?, Skip: { string }?, Service: ((lines: { string }, from: string, to: string) -> { string })? }` | `false` | Shows the hub's own text in the player's language: true, or a table with From, Fixes, Skip and Service. |
| `Transparency` | `number` |  | How much of the game shows through the window, from 0 to 0.6. Left out, the WindowStyle look decides. |
| `UpdateCheck` | `{ Url: string, Current: string?, Notify: boolean?, OnUpdate: ((string, string?) -> ())? }` |  | Reads a version from Url after opening and tells the player when it is newer: { Url, Current, Notify, OnUpdate }. |
| `UpdateLog` | `boolean \| { [string]: any }` | `false` | Adds a tab of releases after the hub's own: true, or a table with Updates and how to show them. |
| `Version` | `string` |  | The text of the tag beside the title, such as "v1.2.0". Left out, there is no tag. |
| `Watermark` | `boolean \| { [string]: any }` | `false` | Adds the floating watermark: true, or the table Window:Watermark takes. |
| `WindowStyle` | `string` | `"Solid"` | Which surface the window is drawn on. One of `Solid`, `Glass`, `Gradient`, `Image`. |

## Tab

`Window:Tab(options)`.

| Option | Type | Default | What it does |
|---|---|---|---|
| `Build` | `(any) -> ()` |  | Fills the tab over later frames so a large hub does not freeze. Rows made in it may not exist on the next line. |
| `Description` | `string` |  | Adds a heading at the top of the page with this line under it. |
| `Group` | `string` |  | A sidebar heading. Tabs that share it sit together and fold together. |
| `Icon` | `Image` |  | The picture on the tab's button. |
| `LockHint` | `string` |  | The lock hint for every row and section in the tab, in place of the window's. |
| `LockText` | `string` |  | The lock wording for every row and section in the tab, in place of the window's. |
| `PaidOnly` | `boolean` | `false` | Locks everything in the tab for players without a paid tier. |
| `SectionStyle` | `string` |  | Which section look this tab's sections draw unless a section names its own. |
| `ShowWhen` | `Condition` |  | Hides the tab unless a flag holds a value: "Flag" or { "Flag", value }. |
| `Tier` | `string` |  | Locks everything in the tab for players below this tier. |
| `Title` | `string` |  | The name on the tab's button. Required. |
| `Visible` | `boolean` | `true` | false builds the tab hidden; SetVisible shows it later. |

## Section

`Tab:Section(options)`.

| Option | Type | Default | What it does |
|---|---|---|---|
| `Background` | `Background` |  | A moving background inside the section: a table with Kind, Colors, Speed, Intensity and Sheen. |
| `Badge` | `string \| { Text: string, Color: Color3? }` |  | A count or short word beside the section's title, or a table with Text and Color. |
| `Collapsed` | `boolean` | `false` | Starts the section folded. |
| `Collapsible` | `boolean` | `true` | false stops a press on the title from folding the section. |
| `Description` | `string` |  | A quieter line under the title that explains the group. It folds with the rows. |
| `Disabled` | `boolean` | `false` | true builds every row in the section greyed. |
| `EnableWhen` | `Condition` |  | Greys the section unless a flag holds a value: "Flag" or { "Flag", value }. |
| `Enabled` | `boolean` | `true` | false builds every row in the section greyed, the same as Disabled = true. |
| `Icon` | `Image` |  | A picture before the section's title. |
| `IconColor` | `string \| Color3` |  | The icon's colour: a theme role name or a Color3. |
| `LockHint` | `string` |  | The second line on the section's lock overlay, in place of the tab's or window's. |
| `LockText` | `string` |  | The wording on the section's lock overlay, in place of the tab's or window's. |
| `MaxHeight` | `number` |  | The height in pixels past which the section's rows scroll. |
| `PaidOnly` | `boolean` | `false` | Covers the section with a lock for players without a paid tier. |
| `PopOut` | `boolean` | `false` | Adds a header button that moves the rows into a floating panel, which stays while the hub is hidden. |
| `ShowWhen` | `Condition` |  | Hides the section unless a flag holds a value: "Flag" or { "Flag", value }. |
| `Side` | `string` | `"Left"` | Which column the section sits in on a page wide enough for two. One of `Left`, `Right`. |
| `Style` | `string` |  | Which section look to draw. Left out, the tab's SectionStyle, then the window's. One of `Card`, `Outlined`, `Flat`, `Glass`, `Accent`, `Inset`, `Header`, `Panel`. |
| `Switch` | `{ Default: boolean?, Flag: string?, Callback: Callback? }` |  | A switch in the header that greys every row while off: { Default, Flag, Callback }. It starts on unless Default = false. |
| `Tabs` | `{ string }` |  | Names of tabs inside the section, reached with section:Tab(name). Rows added to the section go to the first. |
| `Tier` | `string` |  | Covers the section with a lock for players below this tier. |
| `Title` | `string` |  | The heading. Without one the section has no header, so no icon, badge, switch or fold. |
| `Visible` | `boolean` | `true` | false builds the section hidden; SetVisible shows it later. |

## Options every control takes

These go on any control, next to its own options.

| Option | Type | Default | What it does |
|---|---|---|---|
| `Badge` | `string \| { Text: string, Color: Color3? }` |  | A small tag beside the title: a word such as "New" or "Beta", or a table with Text and Color. |
| `Callback` | `Callback` |  | Runs with the new value on every change and every Set. It may yield; errors show under the row. |
| `Description` | `string` |  | A second, quieter line under the title. |
| `Disabled` | `boolean` | `false` | true builds the row greyed and ignoring presses; SetEnabled(true) turns it back on. |
| `EnableWhen` | `Condition` |  | Greys the row unless a flag holds a value: "Flag" or { "Flag", value }. The value may be a function. |
| `Enabled` | `boolean` | `true` | false builds the row greyed, the same as Disabled = true. |
| `Favourite` | `boolean` | `false` | Starts the row in the Favourites tab on the first run. Needs Favourites on the window. |
| `Flag` | `string` |  | A name unique in the window that saves the value in configs and lists the handle in Window.Flags. |
| `Icon` | `Image` |  | A picture before the title. |
| `Info` | `string` |  | Longer help text the player opens from an info icon beside the title. |
| `LockHint` | `string` |  | The second line shown when a tier locks the row, in place of the window's hint. |
| `LockText` | `string` |  | The wording on the row's lock, in place of the window's. "{tier}" becomes the tier's name. |
| `Menu` | `{ MenuItem } \| () -> { MenuItem }` |  | Actions on right-click or long press: a list of { Title, Icon, Callback, Danger, Disabled }, or a function giving one. |
| `PaidOnly` | `boolean` | `false` | Locks the row for players without a paid tier. |
| `Requires` | `{ string }` |  | Executor functions the row needs. It locks and names the ones this executor lacks. |
| `ShowWhen` | `Condition` |  | Hides the row unless a flag holds a value: "Flag" or { "Flag", value }. The value may be a function. |
| `Spotlight` | `string \| { Title: string?, Text: string?, Id: string? }` |  | A one-time pointer at the row for a new feature: text, or { Title, Text, Id }. Dismissing it is remembered. |
| `Style` | `string` |  | Which of the control's looks to draw. Left out, the window's choice for that kind applies. |
| `Tier` | `string` |  | Locks the row for players below this tier. |
| `Title` | `string` |  | The name shown on the control's row. |
| `Tooltip` | `string \| boolean \| { Title: string?, Text: string?, Key: string?, Style: string? }` |  | Hover text, or a table with Title, Text, Key and Style. On a Slider, true or false shows or hides its value bubble. |
| `Visible` | `boolean` | `true` | false builds the control hidden; SetVisible shows it later. |

## Controls

45 kinds. Each is a method on a tab, section, group, page or sheet, and takes the shared options above as well as its own.

### Accordion

A titled row that unfolds to show help text, an FAQ answer or patch notes.

Value: `string`.

| Option | Type | Default | What it does |
|---|---|---|---|
| `Content` | `string` |  | The rich text shown while the row is open. |
| `Open` | `boolean` | `false` | Starts the row unfolded. |

### Banner

An announcement or a game's art at the top of a tab.

Value: `string`.

| Option | Type | Default | What it does |
|---|---|---|---|
| `Button` | `{ Title: string, Callback: Callback? }` |  | A button on the banner: { Title, Callback }. On a narrow row it drops under the words. |
| `Height` | `number` |  | The banner's height in pixels, from 72 to 320. Left out, 132 with a picture and 72 without. |
| `Image` | `Image` |  | A picture filling the banner. Without one it is plain words with no box. |
| `Text` | `string` |  | A line under the banner's title. |

### Button

A press that runs an action once. Not for: A setting that stays on; use Toggle.

Value: `nil`. Looks (`Style`): `Row`, `Filled`, `Outline`, `Danger`, `Soft`, `Ghost`, `Gradient`, `Success`.

| Option | Type | Default | What it does |
|---|---|---|---|
| `Confirm` | `boolean \| string` | `false` | Asks for a second press before running: true, or the wording shown while it waits. |
| `Effect` | `string` |  | Which finish a drawn button plays. Left out, the window's ButtonEffect. One of `Sweep`, `Ripple`, `Lift`, `Glow`, `Press`, `Fill`, `None`. |
| `Hold` | `boolean \| number` | `false` | Seconds the press must be held before the action runs. true means 1. |
| `Keybind` | `Enum.KeyCode \| { Default: Enum.KeyCode?, Flag: string?, Modifiers: boolean? }` |  | A key chip on the row that presses the button: an Enum.KeyCode, or { Default, Flag, Modifiers }. |
| `ShowDone` | `boolean` | `false` | Shows a tick after the Callback returns, or a cross after it fails. |
| `TrailingIcon` | `Image` | `"chevron-right"` | The picture at the right end when the whole row is the button. |
| `Variant` | `string` |  | Which button look to draw. Wins over Style; left out, the whole row is the button. |

### Buttons

Two to four related actions side by side on one row.

Value: `string`. Needs no `Title`.

| Option | Type | Default | What it does |
|---|---|---|---|
| `Buttons` | `{ { Title: string, Icon: Image?, Variant: string?, Color: Color3?, Confirm: boolean?, Callback: Callback? } }` |  | The buttons, each { Title, Icon, Variant, Color, Confirm, Callback }. Color is a brand fill under white words. |
| `Equal` | `boolean` | `false` | Gives every button the width of the widest one. |

### Chart

A chart comparing numbers: shares of a whole, or several series along shared labels. Not for: One number's recent history; Graph is lighter.

Value: `{ any }`.

| Option | Type | Default | What it does |
|---|---|---|---|
| `Format` | `(number) -> string` |  | Turns a number into the text shown for it. Wins over Suffix. |
| `Height` | `number` |  | The chart's height in pixels, from 60 to 320. Left out, 132 for round charts and 140 for the others. |
| `Items` | `{ { Name: string, Value: number, Role: string? } }` |  | The slices of a round chart, each { Name, Value, Role }. |
| `Labels` | `{ string \| number }` |  | The names along the bottom of a line or bar chart, one for each value in a series. |
| `Max` | `number` |  | The top of a line or bar chart's scale. Left out, it fits the values. |
| `Min` | `number` |  | The bottom of a line or bar chart's scale. Left out, it fits the values. |
| `Series` | `{ { Name: string, Values: { number }, Role: string? } }` |  | The lines or bar sets, each { Name, Values, Role }. |
| `Suffix` | `string` |  | Text after each number, such as " ms". |
| `Type` | `string` | `"Line"` | Which kind of chart to draw. |

### Checklist

Several independent on/off items of one kind, all visible at once.

Value: `{ any }`.

| Option | Type | Default | What it does |
|---|---|---|---|
| `Default` | `{ any }` |  | The values that start ticked. Left out, none. |
| `Inline` | `boolean` | `false` | Lays the items side by side instead of one to a line. |
| `SelectAll` | `boolean \| string` | `false` | Adds an item that ticks or clears every other: true, or its wording. |
| `Values` | `{ any }` |  | The items: plain values, or tables with Text and Value. |

### Chips

Compact tag-like choices, such as game modes or filters.

Value: `any`.

| Option | Type | Default | What it does |
|---|---|---|---|
| `AllowNone` | `boolean` | `false` | Lets a press on the picked chip clear it, leaving nothing picked. |
| `Default` | `any` |  | The chip picked at first; a list with Multi. Left out, the first chip, or none with Multi or AllowNone. |
| `Multi` | `boolean` | `false` | Lets several chips be picked. The value becomes a list. |
| `Values` | `{ any }` |  | The chips: plain values, or tables with Text and Value. |

### Code

A block of code with a copy button.

Value: `string`. Needs no `Title`.

| Option | Type | Default | What it does |
|---|---|---|---|
| `Code` | `string` |  | The text shown in the block. |

### ColorPicker

A swatch that opens a picker for a colour.

Value: `Color3`.

| Option | Type | Default | What it does |
|---|---|---|---|
| `Alpha` | `boolean` | `false` | Adds a transparency bar to the picker. The Callback receives it after the colour. |
| `Default` | `Color3` | `Color3.new(1, 1, 1)` | The colour picked at first. |
| `Palette` | `boolean \| { Color3 }` |  | A row of ready colours in the picker: true for the built-in set, or a list of Color3. |
| `Recent` | `boolean` | `true` | false leaves out the row of recently picked colours. |
| `Transparency` | `number` | `0` | The transparency picked at first, from 0 to 1. Used only with Alpha. |

### Countdown

Time left until something the hub knows about, such as a boss spawn or a cooldown.

Value: `number`.

| Option | Type | Default | What it does |
|---|---|---|---|
| `Done` | `string` |  | The text shown once the time has run out. |
| `Ends` | `number` |  | The os.time() moment the countdown reaches zero. Wins over Seconds. |
| `Format` | `(number) -> string` |  | Turns the seconds left into the text shown. |
| `Seconds` | `number` |  | How many seconds to count down from. Without this or Ends, it waits at zero. |

### DatePicker

A chip that opens a calendar for a date, and a time if asked.

Value: `{ Year: number, Month: number, Day: number, Hour: number?, Minute: number? }`.

| Option | Type | Default | What it does |
|---|---|---|---|
| `Default` | `{ Year: number?, Month: number?, Day: number?, Hour: number?, Minute: number? }` |  | The date picked at first: { Year, Month, Day, Hour, Minute }. Missing parts are today, at 12:00. |
| `Time` | `boolean` | `false` | Adds hour and minute to the picker. |
| `WeekStart` | `string` | `"Monday"` | The day each calendar week begins on: "Monday" or "Sunday". |
| `Width` | `number` |  | The chip's width in pixels. Left out, 140, or 170 with Time. |

### Divider

A rule between rows, with a heading on it when given a Title.

Value: `nil`. Needs no `Title`.

No options of its own.

### Dropdown

A box that opens a list for one or several choices too many to show at once. Not for: Two to four options; Segmented or Radio show them all at once.

Value: `any`. Looks (`Style`): `Box`, `Minimal`, `Chips`, `Inline`.

| Option | Type | Default | What it does |
|---|---|---|---|
| `AllowNone` | `boolean` | `false` | Lets a press on the picked option clear it, leaving nothing picked. |
| `Default` | `any` |  | The option picked at first; a list with Multi. Left out, the first, or none with Multi, AllowNone or a Placeholder. |
| `ExcludeSelf` | `boolean` | `false` | With Players, leaves the local player out of the list. |
| `Multi` | `boolean` | `false` | Lets several options be picked. The value becomes a list in Values order. |
| `Placeholder` | `string` |  | The words in the box while nothing is picked; "None" when left out. Giving one stops the first option being picked. |
| `Players` | `boolean` | `false` | Fills the list with the players in the server and keeps it up to date. Values is ignored. |
| `Searchable` | `boolean` |  | Adds a search box to the open list. Left out, it appears above 8 options. |
| `Values` | `{ any }` |  | The options: plain values, tables with Text, Value, Icon, Image, Description and Disabled, or { Heading = "Group" }. |
| `Width` | `number` |  | The box's width in pixels. Left out, 150, or 120 for looks without a box. |

### Gauge

A ring the hub fills to show a share of a maximum, such as health or a cooldown. Not for: A number the player sets; use Knob or Slider.

Value: `number`.

| Option | Type | Default | What it does |
|---|---|---|---|
| `Format` | `(number) -> string` |  | Turns the value into the text in the ring. Wins over Suffix. |
| `Max` | `number` | `100` | The value at which the ring is full. |
| `Min` | `number` | `0` | The value at which the ring is empty. |
| `Role` | `string` | `"accent"` | The theme role that colours the ring. |
| `Size` | `number` | `72` | The ring's width and height in pixels. |
| `Suffix` | `string` |  | Text after the number, such as "%". |
| `Thickness` | `number` |  | The ring's stroke in pixels. Left out, a twelfth of Size and at least 4. |
| `Thresholds` | `{ { At: number, Role: string } }` |  | Colours by fill: each { At, Role } applies at or below that share, from 0 to 1. The lowest match wins. |
| `Value` | `number` |  | The value shown at first. Left out, Min. |

### Graph

A short running history of one number, such as frame rate or coins per minute.

Value: `{ number }`. Looks (`Style`): `Line`, `Area`, `Bars`.

| Option | Type | Default | What it does |
|---|---|---|---|
| `Ceiling` | `number` |  | A fixed top for the scale. Left out, it fits the values. |
| `Format` | `(number) -> string` |  | Turns the newest value into the text beside the title. Wins over Suffix. |
| `Height` | `number` | `80` | The graph's height in pixels, from 40 to 240. |
| `Max` | `number` | `40` | How many values are kept, from 2 to 200. Older ones drop off as new ones are pushed. |
| `Min` | `number` |  | A fixed bottom for the scale. Left out, it fits the values. |
| `Role` | `string` | `"accent"` | The theme role that colours the graph. |
| `Suffix` | `string` |  | Text after the newest value, such as " fps". |
| `Values` | `{ number }` |  | The values shown at first, oldest first. |

### Image

A picture across the row.

Value: `Image`. Needs no `Title`.

| Option | Type | Default | What it does |
|---|---|---|---|
| `Crop` | `boolean` | `false` | Fills the frame and cuts off what overflows, instead of fitting the whole picture inside. |
| `Height` | `number` | `140` | The picture's height in pixels. |
| `Image` | `Image` |  | The picture: an asset id, a URL, a workspace file or an icon name. |

### Input

A field for free text or a number the player types.

Value: `string \| number`. Looks (`Style`): `Boxed`, `Underline`, `Filled`, `Pill`.

| Option | Type | Default | What it does |
|---|---|---|---|
| `Clearable` | `boolean` | `false` | Adds a cross that empties the field. |
| `Counter` | `boolean` | `false` | Shows the typed length against MaxLength. Needs MaxLength; not shown with Numeric. |
| `Default` | `string \| number` |  | The value held at first. Left out, empty text, or 0 with Numeric (drawn as an empty field). |
| `LeadingIcon` | `Image` |  | A picture inside the field, before the text. |
| `Lines` | `number` | `4` | With MultiLine, how many lines tall the field is, from 2 to 12. |
| `Live` | `boolean` | `false` | Runs the Callback on every keystroke instead of when typing ends. Text fields only. |
| `Max` | `number` |  | With Numeric, the largest number kept; a larger one is brought down to it. |
| `MaxLength` | `number` |  | The most characters the field keeps. |
| `Min` | `number` |  | With Numeric, the smallest number kept. The Clearable cross returns to it. |
| `MultiLine` | `boolean` | `false` | Makes the field a text area under the title. Ignored with Numeric. |
| `Numeric` | `boolean` | `false` | Accepts only numbers, and makes the value a number. |
| `Password` | `boolean` | `false` | Shows dots in place of the text while the field is not being typed in. Ignored with MultiLine. |
| `Placeholder` | `string` |  | Faint words in the empty field. |
| `Validate` | `(string \| number) -> (boolean?, string?)` |  | Checks a typed value. Return false and a reason to refuse it; the reason shows under the field. |
| `Width` | `number` | `150` | The field's width in pixels. |

### ItemGrid

A grid of inventory cards to pick from, showing each item's picture, count and rarity.

Value: `any`.

| Option | Type | Default | What it does |
|---|---|---|---|
| `AllowNone` | `boolean` | `false` | Lets a press on the picked card clear it, leaving nothing picked. |
| `Columns` | `number` |  | How many cards sit on a line. Left out, as many as fit and at least 2. |
| `Default` | `any` |  | The card picked at first, by its Value; a list with Multi. Left out, none. |
| `Height` | `number` | `260` | The height in pixels past which the grid scrolls. |
| `Items` | `{ { Title: string?, Name: string?, Image: Image?, Icon: Image?, Rarity: string?, Count: number?, Value: any?, Disabled: boolean? } }` |  | The cards, each { Title, Image, Icon, Rarity, Count, Value, Disabled }. |
| `Multi` | `boolean` | `false` | Lets several cards be picked. The value becomes a list. |
| `Rarities` | `{ { Name: string, Role: string?, Color: Color3? } }` |  | The hub's own rarities, lowest first, each { Name, Role or Color }. Left out, Common up to Mythic. |
| `Search` | `boolean` |  | Adds a search box above the grid. Left out, it appears above 8 items. |
| `Sort` | `string` |  | Orders the cards by "Rarity", "Name" or "Count". Left out, they keep the order given. |

### Keybind

A key chip the player presses and then binds to a key of their choice.

Value: `Enum.KeyCode? \| { Key: Enum.KeyCode, Ctrl: boolean, Shift: boolean, Alt: boolean }?`. Looks (`Style`): `Chip`, `Keycap`, `Brackets`.

| Option | Type | Default | What it does |
|---|---|---|---|
| `ChangedCallback` | `(Enum.KeyCode?) -> ()` |  | Runs with the new key when the player rebinds or clears it. |
| `Default` | `Enum.KeyCode \| string \| { Key: Enum.KeyCode, Ctrl: boolean?, Shift: boolean?, Alt: boolean? }` |  | The key bound at first: an Enum.KeyCode, or with Modifiers "Ctrl+F" or { Key, Ctrl, Shift, Alt }. Left out, none. |
| `Mode` | `string` | `"Press"` | What a press does: "Press" runs the Callback, "Toggle" alternates true and false, "Hold" is true while held. One of `Press`, `Toggle`, `Hold`. |
| `ModeChangedCallback` | `(string) -> ()` |  | Runs with the new mode when the player picks one. |
| `ModePicker` | `boolean` | `false` | Lets the player change the mode by right-clicking or long-pressing the chip. |
| `Modifiers` | `boolean` | `false` | Lets the binding include Ctrl, Shift and Alt. The value becomes { Key, Ctrl, Shift, Alt }. |

### Knob

A compact dial the player turns to set a number. Not for: A precise number the player types; use Slider's value box or Stepper.

Value: `number`.

| Option | Type | Default | What it does |
|---|---|---|---|
| `Default` | `number` |  | The value held at first. Left out, Min. |
| `Format` | `(number) -> string` |  | Turns the value into the text in the ring. Wins over Suffix. |
| `Live` | `boolean` | `true` | false runs the Callback once when a drag ends instead of at every step. |
| `Max` | `number` | `100` | The largest value. |
| `Min` | `number` | `0` | The smallest value. |
| `Role` | `string` | `"accent"` | The theme role that colours the ring. |
| `Size` | `number` | `64` | The dial's width and height in pixels. |
| `Step` | `number` | `1` | The amount between neighbouring values. |
| `Suffix` | `string` |  | Text after the number, such as "%". |
| `Thickness` | `number` |  | The ring's stroke in pixels. Left out, a twelfth of Size and at least 4. |

### Label

One line of text, or a coloured callout for information, a warning or a success.

Value: `string`. Looks (`Style`): `Plain`, `Info`, `Success`, `Warning`, `Danger`, `Note`.

No options of its own.

### Link

An address the player opens elsewhere; a press copies it, since Roblox cannot open a browser.

Value: `string`.

| Option | Type | Default | What it does |
|---|---|---|---|
| `Url` | `string` |  | The address copied on press. Its site name shows under the title unless a Description is given. |

### List

A list shown in place for picking items, or for dragging them into an order. Not for: A long list in a tight section; use Dropdown.

Value: `any`.

| Option | Type | Default | What it does |
|---|---|---|---|
| `AllowNone` | `boolean` | `false` | Lets a press on the picked item clear it, leaving nothing picked. |
| `Default` | `any` |  | The item picked at first; a list with Multi. Left out, none. Ignored with Reorder. |
| `Height` | `number` | `200` | The height in pixels past which the list scrolls, from 80 to 480. |
| `Multi` | `boolean` | `false` | Lets several items be picked. The value becomes a list in Values order. Ignored with Reorder. |
| `Reorder` | `boolean` | `false` | Lets the player drag items into order. The value becomes every item in its current order. |
| `Search` | `boolean` | `false` | Adds a search box above the list. |
| `Values` | `{ any }` |  | The items: plain values, or tables with Text, Value, Icon and Description. |

### Log

Lines the hub writes as it works, with level filters and copy and clear buttons.

Value: `{ string }`.

| Option | Type | Default | What it does |
|---|---|---|---|
| `EmptyText` | `string` | `"Nothing yet"` | The words shown before the first line arrives. |
| `Height` | `number` | `180` | The log's height in pixels, from 80 to 480. |
| `MaxLines` | `number` | `200` | How many lines are kept, from 10 to 2000. The oldest drop off first. |
| `Timestamps` | `boolean` | `true` | false leaves the time off the front of each line. |

### MenuButton

A button that opens a short menu of actions on one thing. Not for: A choice that stays picked; use Dropdown.

Value: `nil`.

| Option | Type | Default | What it does |
|---|---|---|---|
| `Items` | `{ MenuItem }` |  | The menu's actions, each { Title, Icon, Callback, Danger, Disabled }, or { Divider = true } for a rule. |
| `Text` | `string` | `"Actions"` | The word on the button. |
| `Width` | `number` | `200` | The open menu's width in pixels. |

### Pad

Two numbers picked together by moving a dot in a box: an aim offset, a spot on a map, a crosshair's place. Not for: One number (use Slider), or two numbers that have nothing to do with each other (use two Sliders).

Value: `Vector2`.

| Option | Type | Default | What it does |
|---|---|---|---|
| `Default` | `Vector2` |  | Where the dot starts, as a Vector2. Left out, the middle of the range. It is shown, not sent to the Callback. |
| `Height` | `number` | `120` | The box's height in pixels, from 72 to 320. |
| `Live` | `boolean` | `true` | false runs the Callback once when a drag ends, not at every move. |
| `Max` | `number \| Vector2` | `1` | The largest value: a number for both axes, or a Vector2 for each. Right and up are the larger values. |
| `Min` | `number \| Vector2` | `-1` | The smallest value: a number for both axes, or a Vector2 for each. |
| `Step` | `number` |  | Both numbers snap to multiples of this. Left out, they move freely and show two decimals. |
| `Suffix` | `string` |  | Text after each number in the readout, such as " px". |

### PageLink

The row that opens a sub-page. Tab:Page and Section:Page make it; hubs do not call it.

Value: `any`.

| Option | Type | Default | What it does |
|---|---|---|---|
| `Page` | `any` |  | The sub-page a press on the row opens. |

### Paragraph

A titled block of explanation, with a picture and buttons if wanted.

Value: `string`.

| Option | Type | Default | What it does |
|---|---|---|---|
| `Buttons` | `{ { Title: string, Variant: string?, Callback: Callback? } }` |  | Buttons under the text, each { Title, Variant, Callback }. |
| `Content` | `string` |  | The rich text under the title. |
| `Image` | `Image` |  | A picture beside the text. |
| `ImageSize` | `number` | `48` | The picture's width and height in pixels. |

### PlayerList

The players in the server, each with the hub's action buttons, kept up to date.

Value: `string?`.

| Option | Type | Default | What it does |
|---|---|---|---|
| `Actions` | `{ { Title: string, Icon: Image?, Callback: (Player) -> () } }` |  | Buttons on every player's row, each { Title, Icon, Callback }. The Callback receives the Player. |
| `Height` | `number` | `240` | The height in pixels past which the list scrolls, from 90 to 520. |
| `Search` | `boolean` | `true` | false leaves out the search box above the list. |
| `Selectable` | `boolean` | `false` | Lets a row be picked. The value becomes that player's Name. |
| `ShowSelf` | `boolean` | `false` | Lists the local player too. |

### Progress

A bar showing how far along something the hub measures is.

Value: `number`.

| Option | Type | Default | What it does |
|---|---|---|---|
| `Max` | `number` | `100` | The value at which the bar is full. |
| `Suffix` | `string` |  | Shows the value followed by this text. Left out, the readout is a percentage. |
| `Value` | `number` | `0` | The value shown at first. |

### Radio

One choice from two to six options that should all stay visible.

Value: `any`.

| Option | Type | Default | What it does |
|---|---|---|---|
| `AllowNone` | `boolean` | `false` | Lets a press on the picked option clear it, leaving nothing picked. |
| `Default` | `any` |  | The option picked at first. Left out, the first, or none with AllowNone. |
| `Inline` | `boolean` | `false` | Lays the options side by side instead of one to a line. |
| `Values` | `{ any }` |  | The options: plain values, or tables with Text and Value. |

### Rating

A small level picked by pressing one of a row of icons, such as 1 to 5 strength.

Value: `number`.

| Option | Type | Default | What it does |
|---|---|---|---|
| `AllowNone` | `boolean` | `false` | Lets a press on the current level clear the rating to 0. |
| `Default` | `number` | `0` | The level picked at first. |
| `Max` | `number` | `5` | How many icons there are, from 1 to 10. |

### Segmented

Two to four short, mutually exclusive modes on one strip.

Value: `any`.

| Option | Type | Default | What it does |
|---|---|---|---|
| `Default` | `any` |  | The mode picked at first. Left out, or not one of Values, the first. |
| `Stacked` | `boolean` | `false` | Puts the strip under the title at full width, as narrow rows do by themselves. |
| `Values` | `{ any }` |  | The modes, as plain values. |

### Slider

A track for picking a number in a known range. Not for: A handful of named levels (Segmented), unbounded numbers (Input with Numeric) or exact counts (Stepper).

Value: `number \| { number }`. Looks (`Style`): `Line`, `Thin`, `Thick`, `Handle`, `Ticks`, `Bare`, `Block`.

| Option | Type | Default | What it does |
|---|---|---|---|
| `Default` | `number \| { number }` |  | The value shown at first; { low, high } with Range. Only displayed, never applied to the game. Left out, Min. |
| `DefaultMarker` | `boolean` | `false` | Marks the Default's place on the track. |
| `Display` | `string` |  | How the value is shown beside the track. Left out, a box to type in, or nothing for looks that draw it inside. |
| `Format` | `(number) -> string` |  | Turns the value into the text shown. Wins over Prefix, Suffix and Percent. |
| `Live` | `boolean` | `true` | false runs the Callback once when a drag ends instead of at every step. |
| `Max` | `number` | `100` | The largest value. |
| `Min` | `number` | `0` | The smallest value. |
| `Percent` | `boolean` | `false` | Shows the value as its share of the range, from 0% to 100%. |
| `Prefix` | `string` |  | Text before the number, such as "$". |
| `Range` | `boolean` | `false` | Gives the track two knobs. The value becomes { low, high }. |
| `Stacked` | `boolean` | `false` | Puts the track under the title at full width. |
| `Step` | `number` | `1` | The amount between neighbouring values. Its decimals set how many the readout shows. |
| `Suffix` | `string` |  | Text after the number, such as " st/s". |
| `TooltipStyle` | `string` |  | Which shape this slider's value bubble takes. Left out, the window's. One of `Rounded`, `Sharp`, `Pill`, `Plain`. |
| `Width` | `number` | `130` | The track's width in pixels. |

### Space

Empty room between rows.

Value: `nil`. Needs no `Title`.

| Option | Type | Default | What it does |
|---|---|---|---|
| `Height` | `number` | `8` | The gap's height in pixels. |

### Stat

One figure the player reads at a glance, such as ping or coins per hour.

Value: `any`. Looks (`Style`): `Plain`, `Card`.

| Option | Type | Default | What it does |
|---|---|---|---|
| `Change` | `string` |  | A line under the figure, such as "+12% this hour". A leading + is green and a leading - red. |
| `Kind` | `string` |  | Sets the Change line's colour itself: "good", "bad" or "neutral". |
| `Unit` | `string` |  | Small text after the figure, such as "ms". |
| `Value` | `any` |  | The figure shown at first. Left out, the tile shows 0. |

### Stats

Several figures side by side, wrapping onto more lines when the row is narrow.

Value: `{ [string]: any }`. Needs no `Title`.

| Option | Type | Default | What it does |
|---|---|---|---|
| `Columns` | `number` | `3` | The most figures on one line, from 1 to 4. A narrow row fits fewer. |
| `Items` | `{ { Title: string, Value: any?, Unit: string?, Change: string?, Kind: string?, Icon: Image?, Key: string? } }` |  | The figures, each { Title, Value, Unit, Change, Kind, Icon, Key }. Set and Get reach one by its Key, or its Title. |

### Status

A coloured dot and words for a state the player should see at a glance.

Value: `string`.

| Option | Type | Default | What it does |
|---|---|---|---|
| `Kind` | `string` | `"success"` | Which status colour the dot and words take. |
| `Pulse` | `boolean` | `false` | Makes the dot breathe, for a state that is live. |
| `Status` | `string` | `"Ready"` | The words that state the state. |

### Stepper

Minus and plus buttons around a small exact count.

Value: `number`.

| Option | Type | Default | What it does |
|---|---|---|---|
| `Default` | `number` | `0` | The count held at first, brought inside Min and Max. |
| `Drag` | `boolean` | `true` | false stops the number being dragged sideways to change it. |
| `Max` | `number` |  | The largest count. Left out, there is no upper limit. |
| `Min` | `number` |  | The smallest count. Left out, there is no lower limit. |
| `Step` | `number` | `1` | How much each press adds or takes away. |
| `Suffix` | `string` |  | Text after the number, such as "x". |

### Table

Rows and columns of read-only data, such as a leaderboard or item stats.

Value: `{ { any } }`. Needs no `Title`.

| Option | Type | Default | What it does |
|---|---|---|---|
| `Columns` | `{ string \| { Title: string, Width: number?, Align: string? } }` |  | The headings: a name, or { Title, Width, Align }. Width is a share of the row from 0 to 1; the rest share what is left. |
| `EmptyText` | `string` | `"Nothing to show yet"` | The words shown while there are no rows. |
| `MaxHeight` | `number` | `220` | The height in pixels past which the body scrolls. |
| `Rows` | `{ { any } }` |  | The rows shown at first, each a list of cells in column order. |
| `Sortable` | `boolean` | `true` | false stops a press on a heading from sorting by that column. |
| `Striped` | `boolean` | `true` | false leaves out the shading on every other row. |

### Tags

Words the player types and keeps as chips, such as a whitelist of names.

Value: `{ string }`.

| Option | Type | Default | What it does |
|---|---|---|---|
| `AllowDuplicates` | `boolean` | `false` | Lets the same word be added twice. Otherwise a repeat is refused, whatever its capitals. |
| `Default` | `{ string }` |  | The words held at first. |
| `Max` | `number` |  | The most words kept. Once reached, nothing more can be added. |
| `Placeholder` | `string` | `"Type and press Enter"` | Faint words in the entry box. |
| `Suggestions` | `{ string }` |  | Words offered under the box while the player types. |

### Tiles

A few visual options to pick from, each a card with an icon or picture.

Value: `any`.

| Option | Type | Default | What it does |
|---|---|---|---|
| `AllowNone` | `boolean` | `false` | Lets a press on the picked tile clear it, leaving nothing picked. |
| `Columns` | `number` | `3` | How many tiles sit on a line, from 1 to 6. A narrow row shows at most 2. |
| `Default` | `any` |  | The tile picked at first, by its Value; a list with Multi. Left out, the first, or none with Multi or AllowNone. |
| `Height` | `number` |  | Each tile's height in pixels. Left out, 68, or 84 when the first tile has a Description. |
| `Items` | `{ { Title: string?, Icon: Image?, Image: Image?, Description: string?, Value: any?, Disabled: boolean? } }` |  | The tiles, each { Title, Icon, Image, Description, Value, Disabled }. Wins over Values. |
| `Multi` | `boolean` | `false` | Lets several tiles be picked. The value becomes a list. |
| `Values` | `{ any }` |  | The tiles as plain values, read when Items is left out. |

### Toggle

A switch for a setting that applies the moment it is pressed. Not for: An action that happens once (use Button), or a choice between named modes (use Segmented or Radio).

Value: `boolean`. Looks (`Style`): `Switch`, `Large`, `Slim`, `Square`, `Labelled`, `Icon`, `Glow`, `Checkbox`, `Circle`, `Chip`.

| Option | Type | Default | What it does |
|---|---|---|---|
| `Color` | `{ Default: Color3?, Alpha: number?, Flag: string?, Callback: Callback? }` |  | A colour swatch beside the switch: { Default, Alpha, Flag, Callback }. Reached as handle.Color. |
| `Confirm` | `boolean \| string` | `false` | Asks in a dialog before a press turns it on: true, or the sentence shown. Turning off never asks. |
| `Default` | `boolean` | `false` | Whether it starts on. Starting on runs the Callback once, after the hub has built. |
| `Exclusive` | `string` |  | A group name. Turning on one toggle of the group turns the others off. |
| `Keybind` | `{ Default: Enum.KeyCode?, Mode: string?, Flag: string?, Modifiers: boolean? }` |  | A key chip beside the switch: { Default, Mode, Flag, Modifiers }. Mode is "Toggle" unless set to "Hold". |
| `Outline` | `boolean` |  | Shows or hides the hover ring for this toggle. Left out, the window's ToggleOutline decides. |
| `OutlineColor` | `Color3` |  | The hover ring's colour for this toggle. Left out, the window's, then the accent. |
| `Thumb` | `string` |  | Which thumb shape the switch draws. Left out, the window's ToggleThumb; a look with its own thumb keeps it. One of `Circle`, `Oval`, `Square`. |

### Viewport

A 3D preview of a model or the player's character that the player drags to turn.

Value: `Instance?`.

| Option | Type | Default | What it does |
|---|---|---|---|
| `Character` | `boolean` | `false` | Shows the local character and refreshes it on respawn. |
| `Distance` | `number` |  | How far the camera sits from the model, in studs. Left out, it is fitted to the model. |
| `FieldOfView` | `number` | `40` | The camera's field of view in degrees. |
| `Height` | `number` | `180` | The preview's height in pixels. |
| `Model` | `Instance` |  | The Model or BasePart to show. It is copied, never moved. |
| `Spin` | `number` |  | Degrees a second the model turns by itself, only while its tab shows. Left out, it stays still. |

### Waypoints

Places the player saves, renames, reorders and teleports back to.

Value: `{ { Name: string, CFrame: CFrame } }`.

| Option | Type | Default | What it does |
|---|---|---|---|
| `Default` | `{ { Name: string, CFrame: CFrame } }` |  | The places listed at first, each { Name, CFrame }. |
| `GetPosition` | `() -> CFrame?` |  | Returns the CFrame to save as a new place. Left out, the character's root part. |
| `Height` | `number` | `220` | The height in pixels past which the list scrolls. |
| `Max` | `number` | `50` | The most places the list holds. |
| `Teleport` | `(CFrame, string) -> ()` |  | Runs with the CFrame and name when a place is chosen. Left out, the character is moved with PivotTo. |

## Home

`Window:Home(options)`. Every block takes `false` to leave it out.

| Option | Type | Default | What it does |
|---|---|---|---|
| `CopyJoin` | `boolean` | `true` | false leaves out the button that copies a line joining this server. Needs a clipboard. |
| `Discord` | `string \| { [string]: any }` |  | The invite link behind a Join the Discord button, or a table with Link, Icon and Label. Left out, no button. |
| `Game` | `boolean` | `true` | false leaves out the game's name and icon. |
| `Icon` | `Image` | `"house"` | The picture on the Home tab's button. |
| `Identity` | `boolean` | `true` | false leaves out the player's avatar, greeting and key line. |
| `Performance` | `boolean` | `true` | false leaves out the FPS, ping and time in server figures. |
| `Rejoin` | `boolean` | `true` | false leaves out the Rejoin button. |
| `Server` | `boolean` | `true` | false leaves out the player count under the game's name. |
| `ServerHop` | `boolean` | `true` | false leaves out the Server hop button. |
| `Title` | `string` | `"Home"` | The name on the Home tab's button. |
| `Updates` | `boolean` | `true` | false leaves out the button to the newest release. It shows only with an UpdateLog. |

## Notify

`Window:Notify(options)` and `Halcyon:Notify(options)`.

| Option | Type | Default | What it does |
|---|---|---|---|
| `Actions` | `{ { Title: string, Callback: Callback? } }` |  | Buttons on the notice: a list of { Title, Callback }. Pressing one dismisses it. |
| `Avatar` | `number` |  | A user id whose headshot shows in place of the icon. |
| `Close` | `boolean` | `true` | false removes the cross that dismisses the notice. |
| `Content` | `string` |  | The body text under the title. |
| `Countdown` | `string` | `"Bar"` | How the time left is drawn on the notice. |
| `Duration` | `number` | `4` | Seconds on screen; 0 stays until dismissed. A Progress notice stays until Done unless this is set. |
| `Icon` | `Image` |  | The picture on the notice. Left out, the Kind's own icon. |
| `Id` | `string` |  | A name for the notice. A later notice with the same Id updates this one instead of stacking. |
| `Image` | `Image` |  | A picture shown in place of the icon. |
| `Indeterminate` | `boolean` | `false` | Runs a short piece of a Progress notice's bar across it until the hub reports an amount. |
| `Kind` | `string` | `"info"` | Which status the notice carries, which sets its colour and icon. One of `info`, `success`, `warning`, `danger`. |
| `Merge` | `boolean` | `true` | false keeps identical notices apart instead of folding them into one with a count. |
| `OnClick` | `(any) -> ()` |  | Runs with the notice when the player presses its body. |
| `OnDismiss` | `(string) -> ()` |  | Runs when the notice leaves, with the reason: timeout, closed, clicked, swiped, action, cleared or code. |
| `Progress` | `boolean` | `true` | false hides the time-left countdown, whatever Countdown says. |
| `Sound` | `boolean \| string \| number` | `false` | true plays a short chime as the notice appears; a sound id string plays that sound. |
| `Style` | `string` | `"Default"` | Which notice look to draw. One of `Default`, `Timer`, `Compact`, `Banner`, `Progress`, `Accent`, `Glass`, `Achievement`, `Snackbar`, `Island`. |
| `Title` | `string` |  | The notice's heading. |

## Dialog

`Window:Dialog(options)`.

| Option | Type | Default | What it does |
|---|---|---|---|
| `Buttons` | `{ { Title: string, Variant: string?, Delay: number?, Callback: Callback? } }` |  | The buttons, each { Title, Variant, Delay, Callback }. Left out, one Close button. |
| `Content` | `string` |  | The body text under the title. |
| `Dismissible` | `boolean` | `false` | true lets a press outside the dialog, or Escape, close it. |
| `Icon` | `Image` |  | A picture beside the title. |
| `OnClose` | `() -> ()` |  | Runs when the dialog closes, whichever way it closed. |
| `Title` | `string` |  | The dialog's heading. |
| `Width` | `number` | `380` | The widest the dialog's card grows, in pixels. |

## Tab notice

`Tab:Notice(options)`: a callout above the tab's sections.

| Option | Type | Default | What it does |
|---|---|---|---|
| `Content` | `string` |  | The callout's text. |
| `Dismissible` | `boolean` | `false` | true adds a cross that removes the callout. |
| `Kind` | `string` | `"info"` | Which status the callout carries, which sets its colour and icon. |
| `Title` | `string` |  | Bold words before the callout's text. |

## Key system

`KeySystem = { ... }` on CreateWindow, and `Halcyon:Authenticate(options)`.

| Option | Type | Default | What it does |
|---|---|---|---|
| `ButtonEffect` | `string` | `"Sweep"` | Which finish the prompt's buttons play. |
| `Cooldown` | `number` | `30` | Seconds the prompt stays locked after MaxAttempts wrong keys. |
| `DefaultTier` | `string` |  | The name of the tier selected when the prompt opens. Left out, the first. |
| `Discord` | `string \| { [string]: any }` |  | An invite link shown as a button under the prompt, or a table with Link, Icon and Label. Left out, none. |
| `Icon` | `Image` | `"key-round"` | The picture at the top of the prompt. |
| `Keys` | `{ string }` |  | With one tier, the keys that are accepted. |
| `Link` | `string` |  | With one tier, the address where the player gets a key. |
| `MaxAttempts` | `number` | `5` | Wrong keys allowed before the prompt locks for the Cooldown. |
| `Note` | `string` |  | A line under the title saying where to get a key. |
| `OnFail` | `(string) -> ()` |  | Runs with the message after each refused key. |
| `OnSuccess` | `(any) -> ()` |  | Runs with the access table once a key is accepted. |
| `Remote` | `{ [string]: any }` |  | With one tier, a server that checks the key: a table with Url, Method, Headers, Body and Accept. |
| `Reprompt` | `boolean` | `false` | true asks for the key again when the hub is rerun in a session that already passed. |
| `SaveKey` | `boolean` | `true` | false stops an accepted key being written to key.json and tried again on the next run. |
| `ShowExpiry` | `boolean` | `true` | false hides how long a key lasts on the tier cards, the prompt and the profile card. |
| `Tiers` | `{ { [string]: any } }` |  | The tiers from lowest to highest, each with its own way to check a key. Left out, there is one tier. |
| `Title` | `string` |  | The prompt's heading. Left out, the window's Title followed by "access". |
| `Validate` | `(string) -> (any, any?)` |  | Checks a key the tiers' own checks did not accept. Return true, or a tier's name to grant that tier. |

## Settings tab

`Window:SettingsTab(options)`, or `SettingsTab = { ... }` on CreateWindow.

| Option | Type | Default | What it does |
|---|---|---|---|
| `Accent` | `boolean` | `true` | false leaves out the accent colour row. |
| `Anonymous` | `boolean` | `true` | false leaves out the row that hides the player's name and avatar. |
| `Configs` | `boolean` | `true` | false leaves the config block out of the tab. |
| `Errors` | `boolean` | `true` | false leaves out the row that opens the errors panel. |
| `Group` | `string` |  | The sidebar heading the Settings tab sits under. |
| `Icon` | `Image` | `"settings"` | The picture on the Settings tab's button. |
| `Language` | `boolean` | `true` | false leaves out the language row. |
| `MenuKey` | `boolean` | `true` | false leaves out the row that changes the menu key. |
| `Minimize` | `boolean` | `true` | false leaves out the row that picks where a minimised window goes. |
| `Navigation` | `boolean` | `true` | false leaves out the navigation layout row. |
| `Personalise` | `boolean \| { [string]: any }` | `false` | Adds the player's look settings: true, or the table Window:PersonaliseSection takes. |
| `ReduceMotion` | `boolean` | `true` | false leaves out the Reduce motion switch. |
| `Scale` | `boolean` | `true` | false leaves out the interface scale row. |
| `ScaleControl` | `string` |  | "Slider" draws the interface scale row as a slider. Left out, it is a stepper. One of `Stepper`, `Slider`. |
| `Support` | `boolean` | `true` | false leaves out the row that opens the support panel. |
| `Theme` | `boolean` | `true` | false leaves out the theme row. |
| `ThemeBuilder` | `boolean` | `false` | Adds a section where the player makes a theme of their own. |
| `Title` | `string` | `"Settings"` | The name on the Settings tab's button. |
| `Unload` | `boolean` | `true` | false leaves out the Unload button. |

## Config block

`Window:ConfigSection(tabOrSection, options)`.

| Option | Type | Default | What it does |
|---|---|---|---|
| `Icon` | `Image` | `"save"` | The picture before the section's title. |
| `ShareCodes` | `boolean` | `true` | false leaves out the rows that copy and paste a config as a share code. |
| `Side` | `string` |  | Which column the section sits in when the block is added to a tab. One of `Left`, `Right`. |
| `Title` | `string` | `"Configs"` | The section's heading. |

## Personalise section

`Window:PersonaliseSection(tab, options)`.

| Option | Type | Default | What it does |
|---|---|---|---|
| `AccentGradient` | `boolean` | `true` | false leaves out the accent gradient control. |
| `Corners` | `boolean` | `true` | false leaves out the corner roundness control. |
| `Density` | `boolean` | `true` | false leaves out the row spacing control. |
| `Font` | `boolean` | `true` | false leaves out the font control. |
| `NoticePosition` | `boolean` | `true` | false leaves out the control for where notices appear. |
| `SafeStatus` | `boolean` | `true` | false leaves out the colour-blind status colours control. |
| `Side` | `string` |  | Which column the section sits in. One of `Left`, `Right`. |
| `TextSize` | `boolean` | `true` | false leaves out the text size control. |
| `Title` | `string` | `"Personalise"` | The section's heading. |
| `Transparency` | `boolean` | `true` | false leaves out the window transparency control. |

## What's new card

`Window:Changelog(options)`.

| Option | Type | Default | What it does |
|---|---|---|---|
| `Button` | `string` | `"Continue"` | The wording on the button that closes the card. |
| `Counts` | `boolean` | `true` | false leaves out the number beside each kind's heading. |
| `Entries` | `{ string \| { Kind: string?, Title: string?, Text: string? } }` |  | The changes: plain strings, or { Kind, Title, Text } to group them by kind and name the feature. |
| `Force` | `boolean` | `false` | true shows the card even when the player has already seen this version. |
| `Icon` | `Image` | `"bell"` | The picture beside the heading. |
| `Title` | `string` |  | The card's heading. Left out, "What's new in" and the version. |
| `Version` | `string` |  | The version the card is remembered by. Left out, the window's Version; with neither, the call errors. |

## About

`Window:About(tab, options)`.

| Option | Type | Default | What it does |
|---|---|---|---|
| `Credits` | `{ { [string]: any } }` |  | People to thank, each { Name, Role }, one line apiece. |
| `Description` | `string` |  | A paragraph about the hub under its name. Left out, the window's Subtitle. |
| `Discord` | `string` |  | An invite link, listed first among the links. |
| `Links` | `{ { Title: string, Url: string, Icon: Image? } }` |  | Addresses the player can copy, each { Title, Url, Icon }. |
| `Side` | `string` |  | Which column the section sits in. One of `Left`, `Right`. |
| `Title` | `string` | `"About"` | The section's heading. |

## Watermark

`Window:Watermark(options)`, or `Watermark = { ... }` on CreateWindow.

| Option | Type | Default | What it does |
|---|---|---|---|
| `Fields` | `{ string \| () -> string }` | `{ "Title", "Executor", "Time" }` | What the watermark shows, in order: built-in field names, any other text, or functions returning text. |
| `Position` | `UDim2` | `UDim2.fromOffset(12, 12)` | Where the watermark first sits on screen. |
| `Style` | `string` |  | Which watermark look to draw. |

## Keybind list

`Window:KeybindList(options)`, or `KeybindList = { ... }` on CreateWindow.

| Option | Type | Default | What it does |
|---|---|---|---|
| `Position` | `UDim2` | `UDim2.new(0, 12, 0.4, 0)` | Where the list first sits on screen. |
| `Style` | `string` |  | Which keybind list look to draw. |
| `Title` | `string` | `"Keybinds"` | The heading above the keys. |

## Quick bar

`Window:QuickBar(options)`.

| Option | Type | Default | What it does |
|---|---|---|---|
| `Items` | `{ { [string]: any } }` |  | What the bar holds: a toggle's flag or handle, or { Title, Icon, Callback } for a button. |
| `Position` | `UDim2` | `UDim2.new(0.5, 0, 1, -16)` | Where the bar first sits on screen. |

## Looks by kind

A window picks one per kind with `Styles = { Kind = "Name" }`; a control picks its own with `Style`. The first name is the default.

| Kind | Looks |
|---|---|
| `Button` | `Row`, `Filled`, `Outline`, `Danger`, `Soft`, `Ghost`, `Gradient`, `Success` |
| `ButtonEffect` | `Sweep`, `Ripple`, `Lift`, `Glow`, `Press`, `Fill`, `None` |
| `Controls` | `Default`, `Mac` |
| `Dropdown` | `Box`, `Minimal`, `Chips`, `Inline` |
| `Graph` | `Line`, `Area`, `Bars` |
| `Header` | `Bar`, `Tall`, `Wordmark`, `Sidebar` |
| `Input` | `Boxed`, `Underline`, `Filled`, `Pill` |
| `Keybind` | `Chip`, `Keycap`, `Brackets` |
| `KeybindList` | `Card`, `Glass`, `Minimal` |
| `Label` | `Plain`, `Info`, `Success`, `Warning`, `Danger`, `Note` |
| `Minimize` | `Topbar`, `Pill`, `Chip` |
| `Navigation` | `Sidebar`, `Rail`, `Top`, `Dock` |
| `Notification` | `Default`, `Timer`, `Compact`, `Banner`, `Progress`, `Accent`, `Glass`, `Achievement`, `Snackbar`, `Island` |
| `Open` | `Rise`, `Pop`, `Zoom`, `Drop`, `Slide`, `Unroll`, `None` |
| `PageTransition` | `Rise`, `Slide`, `None` |
| `Section` | `Card`, `Outlined`, `Flat`, `Glass`, `Accent`, `Inset`, `Header`, `Panel` |
| `Slider` | `Line`, `Thin`, `Thick`, `Handle`, `Ticks`, `Bare`, `Block` |
| `SliderTooltip` | `Rounded`, `Sharp`, `Pill`, `Plain` |
| `Stat` | `Plain`, `Card` |
| `TabIndicator` | `Bar`, `Pill`, `Underline`, `Dot`, `Glow`, `Fill`, `Text` |
| `Thumb` | `Circle`, `Oval`, `Square` |
| `Toggle` | `Switch`, `Large`, `Slim`, `Square`, `Labelled`, `Icon`, `Glow`, `Checkbox`, `Circle`, `Chip` |
| `Tooltip` | `Card`, `Plain`, `Follow` |
| `TopbarImage` | `Circle`, `Rounded`, `Square`, `Squircle`, `Ring`, `Badge` |
| `UpdateLog` | `Timeline`, `Cards`, `Compact` |
| `Watermark` | `Card`, `Pill`, `Accent`, `Minimal` |
| `Window` | `Solid`, `Glass`, `Gradient`, `Image` |

## Themes, presets, switches

- Themes (`Theme`): `Midnight`, `Onyx`, `Rose`, `Aqua`, `Ember`, `Forest`, `Amethyst`, `Crimson`, `Glacier`, `Daylight`, `OLED`, `Contrast`, `Sunset`, `Ocean`, `Aurora`, `Latte`.
- Presets (`Preset`): `Classic`, `Minimal`, `Glass`, `Neon`, `Compact`, `Carbon`, `Soft`, `Brutal`, `Terminal`, `Ink`, `Bubble`, `Mac`, `Overlay`, `Paper`, `Couch`.
- Switches (`Window:Set` and `Window:Get`): `Animations`, `Blur`, `Close`, `CommandPalette`, `Drag`, `KeybindList`, `Minimizable`, `Minimize`, `NotificationCenter`, `OpenButton`, `Profile`, `Resizable`, `Resize`, `Search`, `SettingsTab`, `Shadow`, `ShowVersion`, `Snap`, `Tooltips`, `Watermark`.
