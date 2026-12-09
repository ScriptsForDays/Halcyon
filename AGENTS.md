# Working on Halcyon

Halcyon is a Roblox UI library for script hubs. Hubs load one file, `dist/Halcyon.luau`, with `loadstring`; that file is built from `src/`. This page is for whoever changes the library, person or AI assistant. To write a hub *with* Halcyon, read `LLM.txt` instead.

## Commands

| Task | Command |
|---|---|
| Build `dist/` | `npm run build` |
| Check `dist/` matches `src/` | `npm run check` |
| Every test and check | `npm test` |
| Suites whose file name contains a word | `node tools/test.mjs motion` |
| Rebuild the built-in icon table | `npm run icons` |
| Rewrite the generated reference only | `node tools/gen-api.mjs` |

Building and testing need Node and the standalone `luau` binary on PATH (or `LUAU_BIN`). CI runs the build check and the tests on every push.

## Where things are

```
src/
  Halcyon.luau    the entry: CreateWindow and everything called on Halcyon itself
  Core/           building blocks that know nothing about windows
  Themes/         colour palettes and presets
  Overlays/       things that float above the window
  Elements/       the controls a hub adds to a section, one file each
  Containers/     what holds controls: tabs, sections, sheets, popped-out sections
  Features/       whole parts of a hub: key system, configs, home, update log
  Window/         the window itself
  Locales/        the built-in text in eight languages
```

A folder may require from the folders above it in that list, never below. `tools/bundle.mjs` fails the build otherwise (`LAYERS` there is the exact table). So a module that many folders need belongs low: `Translate` and `Background` are in `Core/` for that reason.

| Looking for | Open |
|---|---|
| A control (`Toggle`, `Slider`, `Dropdown`...) | `Elements/<Name>.luau`. `Choices` holds Radio, Checklist and Chips; `Gauge` holds Gauge and Knob; `Stat` holds Stat and Stats |
| What every control shares: title, description, lock, disabled, hover, search highlight | `Elements/Row.luau` |
| How a control gets onto tabs and sections, flags, `ShowWhen`, tiers | `Elements/Registry.luau` |
| Every option name and its type | `Core/Schema.luau` |
| Named looks (`Style = "Checkbox"`) and how one is picked | `Core/Styles.luau`; each look is registered at the top of the file that draws it |
| Radius, density and text size scales | `Core/Tokens.luau` |
| Colours by role, theme switching | `Core/Theme.luau`, `Themes/Palettes.luau` |
| Presets (`Preset = "Glass"`) | `Themes/Presets.luau` |
| Tweens, springs, reduced motion | `Core/Motion.luau`; button and loading effects in `Core/Effects.luau` |
| Creating instances, fonts, corners, padding, icons | `Core/Create.luau` |
| Cleanup | `Core/Scope.luau`: everything a window, tab or control makes goes into one |
| Executor functions, files, http | `Core/Env.luau` |
| Built-in wording and its translations | `Core/Strings.luau`, `Locales/` |
| How a window is made and laid out, `Window:Tab`, flags | `Window/Window.luau` |
| The rest of a window's methods, one file per job | `Window/Topbar.luau`, `Navigation.luau`, `Search.luau`, `Surface.luau` (shadow, fill, background), `Visibility.luau` (show, hide, minimise), `Frame.luau` (focus ring, snapping, resize grip), `Tiers.luau`, `Configs.luau`, `Preferences.luau`, `Lifecycle.luau` (unload, per-game modules) |
| Header looks, live switches (`Window:Set`), tab reordering, layout sizes | `Window/Header.luau`, `Switches.luau`, `TabOrder.luau`, `Layout.luau` |
| The kinds of change an update lists | `Core/UpdateKinds.luau` |
| Notifications, dialogs, menus, tooltips, the command palette | `Overlays/` |
| Loading screen, What's new card, About, empty states, lock screen | `Overlays/Panels.luau` |
| Key system, configs, Home, profile, update log, favourites, per-game modules | `Features/` |

## How it fits together

- **One registry for controls.** `Registry.install` gives every container the same methods (`:Toggle`, `:Slider`...) from the `MODULES` table, and does once what each control needs: claim its `Flag`, make it searchable, apply tiers and `ShowWhen`.
- **One Row under every control.** A control calls `Row.new(container, options)` and puts its own widget in `row.slot`. Lock, disabled and hover states come with the row.
- **Colours are roles.** `Create.new("Frame", { Theme = { BackgroundColor3 = "surface" } })` binds the property, so a theme change recolours what is on screen. Never write a colour literal for something a theme should own.
- **Looks are data.** `Styles.register("Toggle", "Slim", { ... })` adds a look; `Styles.pick(kind, options.Style, window)` returns the one in force. The first look registered for a kind is its default, so add new ones after it.
- **Motion goes through `Motion`.** `Motion.tween` for a change nothing interrupts, `Motion.spring` or `Motion.follow` for one the player can reverse part-way. Never connect to a frame event for an animation yourself: `Motion` listens only while something moves, and the tests fail a listener that never lets go.
- **A window is one table with methods from several files.** Each file in `Window/` beside `Window.luau` returns a table of methods, and `Window.luau` copies them onto `Window`. A new window method goes in the file for its job.
- **Everything is owned.** Add connections, instances, threads and springs to the nearest `Scope`. `Window:Unload` is one `clean()`.

## The build has rules

`tools/bundle.mjs` wraps each file as a function and trims every line, so:

- requires are relative strings: `require("../Core/Theme")`. Anything else is not seen.
- no string may span lines (no `[[ ]]` over several lines, no `\z`). Join it from one-line strings.
- two modules may not require each other. When B needs something from A that requires B, A hands it over at run time (`Section:Page` is defined in `Containers/Tab.luau` for this reason: Tab requires Section).
- `__VERSION__` is replaced with the version in `package.json`.

`dist/` is committed. Rebuild before every commit that touches `src/`.

## Tests

`tools/test.mjs` joins `tests/stubs.luau`, the bundle and one `tests/<name>.test.luau` into a single chunk and runs it with `luau`. A test is top-level code with `Halcyon`, `Stub`, `game`, `task` and `Enum` in scope.

- Assert with `Stub.check(condition, label)` and `Stub.equal(actual, expected, label)`. The label says what should be true.
- Act with `Stub.click`, `Stub.key`, `Stub.drag`; move time with `Stub.advance(seconds)`.
- Tweens finish at once. Springs finish inside `Stub.flush()`, which every helper above calls. To look at motion part-way, set `Stub.manualFrames = true` and step with `Stub.frame()`.
- `-- setup: <code>` lines run before the library loads, to remove an executor function for one suite.

The stubs have no layout and a forgiving tween, so they prove values, callbacks, saved data and cleanup, not pixels. After changing input, layout or animation, load the build into Roblox Studio and press the control: `tools/studio-sweep.luau` builds every control in every look and reports engine errors, and `tools/README.md` says how to load it.

## Checklists

**A new control**
1. `src/Elements/<Name>.luau`, built on `Row.new`, returning the row's `handle` with `Get` and `Set`.
2. Add it to `MODULES` in `Elements/Registry.luau`.
3. Add its options and value type to `Schema.elements` in `Core/Schema.luau`. Describe it and each option in `tools/api-docs.luau`.
4. Any text it shows on its own goes through `Strings.get("...")`, with a line in each of the eight files in `Locales/`.
5. A test in `tests/`, an entry in `LLM.txt` and `docs/api.md`, a line in `example/Example.luau`, a variant in `tools/studio-sweep.luau`.
6. `npm run build`, `npm test`, then Studio.

**A new look for an existing control**: `Styles.register` after the existing looks in the control's file, draw it from the spec, add it to the looks list in `LLM.txt` and `docs/styles.md`, add a test in `tests/styles.test.luau` or the control's suite.

**A new option on something that exists**: read it as `options.Name`, add it to the right table in `Core/Schema.luau`, describe it in `tools/api-docs.luau`, then `npm run build`, which rewrites `docs/reference.md`, `dist/halcyon.api.json` and the reference at the end of `LLM.txt`. The tests fail if any of these is missing or stale. If it takes one of a few words, list them in `Schema.oneOf`.

**A new theme**: a palette with every role in `Themes/Palettes.luau`; `tests/core.test.luau` checks each text role's contrast.

**A release**: move `## Unreleased` in `CHANGELOG.md` under the new version, set `version` in `package.json`, `npm run build`, `npm test`, commit as `Release X.Y.Z`.

## Writing

Interface text is sentence case with no full stop on labels. Comments say why, not what. Commit subjects say what changed in plain words; no prefixes, no AI credit.
