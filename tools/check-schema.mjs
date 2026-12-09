// Keeps src/Core/Schema.luau honest: every option a source file reads must be
// listed there (or Debug would call a real option unknown). With --docs it
// also checks that LLM.txt mentions every option the schema lists.

import { readFileSync, readdirSync, statSync } from "node:fs";
import { dirname, join, relative } from "node:path";
import { fileURLToPath } from "node:url";

const ROOT = join(dirname(fileURLToPath(import.meta.url)), "..");
const SRC = join(ROOT, "src");

// `options` in these files is a table one module hands another, never one a
// hub writes, so its keys stay out of the schema. `true` skips the file; a
// list skips only those keys. Compat reads other libraries' option names on
// purpose, to turn them into Halcyon's.
const INTERNAL = {
	"Elements/Compat.luau": true,
	"Core/Arc.luau": true,
	"Core/Env.luau": true,
	"Overlays/Popup.luau": true,
	"Overlays/Dialog.luau": ["Name", "LayoutOrder", "Size", "Variant", "Effect"],
};

// Option names are the keys written as `Name = "type"` inside Schema.luau.
export function schemaKeys() {
	const source = readFileSync(join(SRC, "Core", "Schema.luau"), "utf8");
	return new Set([...source.matchAll(/\b([A-Z][A-Za-z]*) = (?:"|values\b)/g)].map((match) => match[1]));
}

function sources(directory) {
	return readdirSync(directory)
		.sort()
		.flatMap((name) => {
			const path = join(directory, name);
			if (statSync(path).isDirectory()) {
				return sources(path);
			}
			return name.endsWith(".luau") ? [path] : [];
		});
}

export function checkSchema({ docs = false } = {}) {
	const known = schemaKeys();
	const problems = [];
	const files = sources(SRC);
	const seen = new Set();
	for (const path of files) {
		const name = relative(SRC, path).replace(/\\/g, "/");
		seen.add(name);
		const internal = INTERNAL[name];
		if (internal === true) {
			continue;
		}
		const source = readFileSync(path, "utf8");
		for (const match of source.matchAll(/\boptions\.([A-Z][A-Za-z]*)/g)) {
			if (!known.has(match[1]) && !(internal || []).includes(match[1])) {
				problems.push(`${name} reads options.${match[1]}, which Schema.luau doesn't list`);
			}
		}
	}
	for (const name of Object.keys(INTERNAL)) {
		if (!seen.has(name)) {
			problems.push(`tools/check-schema.mjs names ${name}, which is not in src/`);
		}
	}
	if (docs) {
		const guide = readFileSync(join(ROOT, "LLM.txt"), "utf8");
		for (const key of known) {
			if (!new RegExp(`\\b${key}\\b`).test(guide)) {
				problems.push(`LLM.txt never mentions the option ${key}`);
			}
		}
	}
	return [...new Set(problems)];
}

if (process.argv[1] === fileURLToPath(import.meta.url)) {
	const problems = checkSchema({ docs: process.argv.includes("--docs") });
	console.log(problems.length === 0 ? "schema matches the sources" : problems.join("\n"));
	process.exit(problems.length === 0 ? 0 : 1);
}
