// Builds src/ into two distributions of the same code:
//
//   dist/Halcyon.luau   one file, for executors to loadstring
//   dist/Halcyon.rbxmx  a Studio model: a Halcyon ModuleScript whose module
//                       definitions are split across child ModuleScripts,
//                       because Studio refuses a script source of 200,000
//                       characters or more
//
// and dist/Halcyon.types.luau, Luau types printed from src/Core/Schema.luau
// by tools/gen-types.luau (needs the luau binary, as the tests do).
//
// Every source module uses relative string requires ("./Signal", "../Core/Theme").
// Each is resolved at build time, so a require that points nowhere fails here
// and never at runtime. So do two modules that require each other, a module
// that requires from a folder above its own (see LAYERS), and a string that
// spans lines (the bundle trims every line, which would change it). Run with
// --check to fail when dist/ trails src/.

import { execFileSync } from "node:child_process";
import { readFileSync, writeFileSync, readdirSync, statSync, mkdirSync, existsSync } from "node:fs";
import { dirname, join, posix, relative } from "node:path";
import { fileURLToPath } from "node:url";

const ROOT = join(dirname(fileURLToPath(import.meta.url)), "..");
const SRC = join(ROOT, "src");
const DIST = join(ROOT, "dist");
const SINGLE = join(DIST, "Halcyon.luau");
const MODEL = join(DIST, "Halcyon.rbxmx");
const TYPES = join(DIST, "Halcyon.types.luau");
// Where the Studio parts are also written as plain files, for tools that load
// them into a running Studio session. Not committed.
const STUDIO_PARTS = join(ROOT, ".build", "studio");
const ENTRY = "Halcyon";
const REQUIRE = /require\("(\.\.?\/[^"]+)"\)/g;
// Studio's limit is below 200,000; parts stop well short of it.
const PART_LIMIT = 180000;

function listModules(directory) {
	const found = [];
	for (const name of readdirSync(directory).sort()) {
		const path = join(directory, name);
		if (statSync(path).isDirectory()) {
			found.push(...listModules(path));
		} else if (name.endsWith(".luau")) {
			found.push(path);
		}
	}
	return found;
}

function moduleKey(path) {
	return relative(SRC, path).replace(/\\/g, "/").replace(/\.luau$/, "");
}

const IMPORT = [
	"local modules, loaded, loading = {}, {}, {}",
	"local function import(name)",
	"if loaded[name] ~= nil then",
	"return loaded[name]",
	"end",
	'assert(not loading[name], "Halcyon: circular require of " .. name)',
	"loading[name] = true",
	"local result = modules[name]()",
	"loading[name] = nil",
	"loaded[name] = result",
	"return result",
	"end",
].join("\n");

// The line a string that spans lines starts on, or 0. Only a long bracket
// string, a backslash before a line break and \z can do that in Luau.
export function multilineString(source) {
	let position = 0;
	let line = 1;
	const longBracket = () => /^\[(=*)\[/.exec(source.slice(position, position + 16));
	// Moves past a long bracket and says whether it held a line break.
	const skipLong = (level) => {
		const close = `]${"=".repeat(level)}]`;
		const end = source.indexOf(close, position);
		const stop = end < 0 ? source.length : end + close.length;
		const breaks = source.slice(position, stop).split("\n").length - 1;
		line += breaks;
		position = stop;
		return breaks > 0;
	};
	// Reads code up to the `}` that ends an interpolation, or to the end.
	const code = (untilBrace) => {
		let depth = 0;
		while (position < source.length) {
			const char = source[position];
			if (char === "\n") {
				line += 1;
				position += 1;
			} else if (source.startsWith("--", position)) {
				position += 2;
				const long = longBracket();
				if (long) {
					skipLong(long[1].length);
				} else {
					const end = source.indexOf("\n", position);
					position = end < 0 ? source.length : end;
				}
			} else if (char === '"' || char === "'" || char === "`") {
				const found = quoted(char);
				if (found) {
					return found;
				}
			} else if (char === "[" && longBracket()) {
				const start = line;
				if (skipLong(longBracket()[1].length)) {
					return start;
				}
			} else if (untilBrace && char === "{") {
				depth += 1;
				position += 1;
			} else if (untilBrace && char === "}") {
				if (depth === 0) {
					return 0;
				}
				depth -= 1;
				position += 1;
			} else {
				position += 1;
			}
		}
		return 0;
	};
	const quoted = (quote) => {
		const start = line;
		position += 1;
		while (position < source.length && source[position] !== quote && source[position] !== "\n") {
			if (source[position] === "\\") {
				if (source[position + 1] === "\n" || source[position + 1] === "z") {
					return start;
				}
				position += 2;
			} else if (quote === "`" && source[position] === "{") {
				position += 1;
				const found = code(true);
				if (found) {
					return found;
				}
				position += 1;
			} else {
				position += 1;
			}
		}
		if (source[position] === quote) {
			position += 1;
		}
		return 0;
	};
	return code(false);
}

// The first chain of modules that leads back to where it started, or null.
export function requireCycle(graph) {
	const done = new Set();
	const path = [];
	const visit = (key) => {
		const at = path.indexOf(key);
		if (at >= 0) {
			return [...path.slice(at), key];
		}
		if (done.has(key)) {
			return null;
		}
		path.push(key);
		for (const next of graph.get(key) || []) {
			const cycle = visit(next);
			if (cycle) {
				return cycle;
			}
		}
		path.pop();
		done.add(key);
		return null;
	};
	for (const key of graph.keys()) {
		const cycle = visit(key);
		if (cycle) {
			return cycle;
		}
	}
	return null;
}

// The folders of src/, lowest layer first, and the folders each may require
// from. A module that reaches upward is in the wrong folder, or the thing it
// needs is. Halcyon.luau at the root may require anything.
const LAYERS = {
	Locales: [],
	Core: ["Locales"],
	Themes: ["Core"],
	Overlays: ["Core"],
	Elements: ["Core", "Overlays"],
	Containers: ["Core", "Overlays", "Elements"],
	Features: ["Core", "Overlays", "Elements", "Containers"],
	Window: ["Core", "Themes", "Overlays", "Elements", "Containers", "Features"],
};
// Every row can carry a star, so the registry that builds rows needs the
// player's list of them, which is a feature.
const UPWARD = new Set(["Elements/Registry -> Features/Favourites"]);

// The requires that break LAYERS, as sentences.
export function misplaced(graph) {
	const problems = [];
	for (const [key, needs] of graph) {
		const folder = posix.dirname(key);
		if (folder === ".") {
			continue;
		}
		if (!LAYERS[folder]) {
			problems.push(`${key} is in ${folder}/, which tools/bundle.mjs has no layer for`);
			continue;
		}
		for (const need of needs) {
			const from = posix.dirname(need);
			if (from !== folder && !LAYERS[folder].includes(from) && !UPWARD.has(`${key} -> ${need}`)) {
				problems.push(`${key} requires ${need}, but ${folder}/ may only require from ${[folder, ...LAYERS[folder]].join(", ")}`);
			}
		}
	}
	return problems;
}

// One `modules["Key"] = function() ... end` block per source file.
function definitions() {
	const files = listModules(SRC);
	const keys = new Set(files.map(moduleKey));
	const version = JSON.parse(readFileSync(join(ROOT, "package.json"), "utf8")).version;
	const graph = new Map();
	const blocks = files.map((file) => {
		const key = moduleKey(file);
		const original = readFileSync(file, "utf8").replace(/\r\n/g, "\n");
		const spanning = multilineString(original);
		if (spanning > 0) {
			throw new Error(`${key}: the string on line ${spanning} spans lines, and the bundle trims each line. Join it from one-line strings.`);
		}
		const needs = [];
		graph.set(key, needs);
		const source = original.replace(REQUIRE, (_, target) => {
			const resolved = posix.normalize(posix.join(posix.dirname(key), target));
			if (!keys.has(resolved)) {
				throw new Error(`${key}: require("${target}") resolves to ${resolved}, which does not exist`);
			}
			needs.push(resolved);
			return `import("${resolved}")`;
		});
		// Whole-line comments, blank lines and indentation are left out to
		// keep the output small; src/ keeps them. No source file holds a
		// multi-line string, so no string's contents change.
		const body = source
			.trimEnd()
			.split("\n")
			.filter((line) => line.trim() !== "" && !/^\s*--(?!\[)/.test(line))
			.map((line) => line.trimStart())
			.join("\n")
			.replace("__VERSION__", version);
		return `modules["${key}"] = function()\n${body}\nend`;
	});
	const cycle = requireCycle(graph);
	if (cycle) {
		throw new Error(`these modules require each other: ${cycle.join(" -> ")}`);
	}
	const upward = misplaced(graph);
	if (upward.length > 0) {
		throw new Error(upward.join("\n"));
	}
	return { blocks, version };
}

function header(version) {
	return [
		`-- Halcyon ${version} | MIT License | https://github.com/ScriptsForDays/Halcyon`,
		"-- Generated by tools/bundle.mjs from src/. Edit the sources, not this file.",
	].join("\n");
}

export function bundle() {
	const { blocks, version } = definitions();
	return [header(version), IMPORT, ...blocks, `return import("${ENTRY}")`, ""].join("\n");
}

// The Studio build: the loader, then the definitions in parts below the limit.
export function studioParts() {
	const { blocks, version } = definitions();
	const parts = [];
	let current = [];
	let length = 0;
	for (const block of blocks) {
		if (block.length > PART_LIMIT) {
			throw new Error(`one module is ${block.length} characters, over the ${PART_LIMIT} a Studio part may hold`);
		}
		if (length + block.length > PART_LIMIT && current.length > 0) {
			parts.push(current);
			current = [];
			length = 0;
		}
		current.push(block);
		length += block.length + 1;
	}
	parts.push(current);

	const main = [
		header(version),
		IMPORT,
		"-- Each child holds some of the module definitions; it is called once with the shared table.",
		"local children = script:GetChildren()",
		"table.sort(children, function(a, b) return a.Name < b.Name end)",
		"for _, child in children do",
		'if child:IsA("ModuleScript") then',
		"require(child)(modules, import)",
		"end",
		"end",
		`return import("${ENTRY}")`,
		"",
	].join("\n");
	const children = parts.map((part, index) => ({
		name: `Part${String(index + 1).padStart(2, "0")}`,
		source: `return function(modules, import)\n${part.join("\n")}\nend\n`,
	}));
	return { main, children };
}

function cdata(text) {
	if (text.includes("]]>")) {
		throw new Error("a module contains ]]>, which cannot sit inside a CDATA section");
	}
	return `<![CDATA[${text}]]>`;
}

function item(name, source, referent, inner = "") {
	return [
		`<Item class="ModuleScript" referent="RBX${referent}">`,
		"<Properties>",
		`<string name="Name">${name}</string>`,
		`<ProtectedString name="Source">${cdata(source)}</ProtectedString>`,
		"</Properties>",
		inner,
		"</Item>",
	].join("\n");
}

export function studioModel() {
	const { main, children } = studioParts();
	const inner = children.map((child, index) => item(child.name, child.source, index + 1)).join("\n");
	return ['<roblox version="4">', item("Halcyon", main, 0, inner), "</roblox>", ""].join("\n");
}

// The types file: the schema module's source, then the generator, run as
// one chunk so the generator sees `Schema`.
export function types() {
	const schema = readFileSync(join(SRC, "Core", "Schema.luau"), "utf8").replace(/\r\n/g, "\n");
	const generator = readFileSync(join(ROOT, "tools", "gen-types.luau"), "utf8").replace(/\r\n/g, "\n");
	const chunk = `local Schema = (function()\n${schema}\nend)()\n\n${generator}`;
	mkdirSync(join(ROOT, ".build"), { recursive: true });
	const path = join(ROOT, ".build", "gen-types.luau");
	writeFileSync(path, chunk);
	const output = execFileSync(process.env.LUAU_BIN || "luau", [path], { encoding: "utf8" });
	return output.replace(/\r\n/g, "\n");
}

if (process.argv[1] === fileURLToPath(import.meta.url)) {
	const single = bundle();
	const model = studioModel();
	const typed = types();
	if (process.argv.includes("--check")) {
		const stale = [
			[SINGLE, single],
			[MODEL, model],
			[TYPES, typed],
		].filter(([path, expected]) => !existsSync(path) || readFileSync(path, "utf8") !== expected);
		if (stale.length > 0) {
			console.error(`${stale.map(([path]) => relative(ROOT, path)).join(", ")} out of date. Run: node tools/bundle.mjs`);
			process.exit(1);
		}
		console.log("dist/ is current");
	} else {
		mkdirSync(DIST, { recursive: true });
		writeFileSync(SINGLE, single);
		writeFileSync(MODEL, model);
		writeFileSync(TYPES, typed);
		const { main, children } = studioParts();
		mkdirSync(STUDIO_PARTS, { recursive: true });
		writeFileSync(join(STUDIO_PARTS, "Halcyon.luau"), main);
		for (const child of children) {
			writeFileSync(join(STUDIO_PARTS, `${child.name}.luau`), child.source);
		}
		writeFileSync(join(STUDIO_PARTS, "parts.txt"), children.map((child) => child.name).join("\n"));
		console.log(`wrote dist/Halcyon.luau (${single.length} characters) and dist/Halcyon.rbxmx (${children.length} parts)`);
	}
}
