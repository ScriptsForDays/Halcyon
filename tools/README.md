# Tools

Everything here runs with Node, plus the standalone `luau` binary for the files ending in `.luau`.

| File | What it does |
|---|---|
| `bundle.mjs` | Builds `src/` into `dist/Halcyon.luau` (one file for executors), `dist/Halcyon.rbxmx` (a Studio model) and `dist/Halcyon.types.luau`. `--check` fails when `dist/` is out of date. It also fails the build on a require that points nowhere, two modules that require each other, a module requiring from a folder above its own, and a string that spans lines |
| `test.mjs` | Runs every `tests/*.test.luau` against the bundle, then the three checks below. An argument keeps only the suites whose file name contains it |
| `check-schema.mjs` | Every `options.Name` the sources read is listed in `src/Core/Schema.luau`; with `--docs`, `LLM.txt` mentions every option the schema lists |
| `check-strings.mjs` | Every built-in text has a line in each language pack, and no pack holds a line nothing uses |
| `api-docs.luau` | What each option does and its default, one line each. The generated docs take their wording from here |
| `check-api.mjs` | Every option in the schema is described in `api-docs.luau`, and nothing else is |
| `gen-api.mjs` | Writes `dist/halcyon.api.json`, `docs/reference.md` and the reference at the end of `LLM.txt` from the schema, the descriptions and the built library. `--check` fails when one is stale |
| `check-tools.mjs` | The bundler's own guards still catch what they are for |
| `gen-types.luau` | Prints the types file from the schema; `bundle.mjs` runs it |
| `build-icons.mjs` | Downloads the pinned Lucide pack and writes `src/Core/IconData.luau`. Needs the network; run it only to add an icon |
| `studio-sweep.luau` | Run inside Roblox Studio: builds every control in every look, drives its methods, and reports engine errors and broken layout |
| `studio-driver.luau` | Appended to the example in Studio so a script can put the window into a known state for a screenshot |

## Loading a build into Roblox Studio

The headless tests cannot see layout or real tween timing, so anything visual is checked in Studio.

1. `npm run build`. This also writes `.build/studio/`: `Halcyon.luau`, the `PartNN.luau` files it needs as children, and `parts.txt` naming them.
2. Either insert `dist/Halcyon.rbxmx` into ReplicatedStorage by hand, or serve the repo (`python -m http.server 8123 --bind 127.0.0.1`) and have a script in the Edit datamodel fetch those files with `HttpService:GetAsync` into a `Halcyon` ModuleScript with one child ModuleScript per part.
3. Start a play session and `require` it from a LocalScript.
4. For the sweep, load `tools/studio-sweep.luau` the same way as a ModuleScript and call `require(sweep)(require(library))` on the client. It returns its report as text.

Remove the instances from the place afterwards.
