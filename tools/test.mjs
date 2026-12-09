// Runs the behaviour tests headless under the standalone `luau` binary.
//
// The Roblox engine is not available there, so tests/stubs.luau models the
// parts the library touches: instances, signals, tweens, the task scheduler
// and executor file functions. The stubs, the bundle and one test file are
// joined into a single chunk so the bundle sees the stubs as upvalues. A test
// file may carry "-- setup: <code>" lines, which run before the bundle loads.
//
// This proves values, callbacks, ownership and saved data. It cannot prove
// pixels; those are checked in Roblox Studio.

import { execFileSync } from "node:child_process";
import { readFileSync, writeFileSync, readdirSync, mkdirSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { bundle } from "./bundle.mjs";
import { checkStrings } from "./check-strings.mjs";
import { checkSchema } from "./check-schema.mjs";
import { checkTools } from "./check-tools.mjs";
import { checkApi } from "./check-api.mjs";
import { checkGenerated } from "./gen-api.mjs";

const ROOT = join(dirname(fileURLToPath(import.meta.url)), "..");
const TESTS = join(ROOT, "tests");
const BUILD = join(ROOT, ".build");
const LUAU = process.env.LUAU_BIN || "luau";

const read = (path) => readFileSync(path, "utf8").replace(/\r\n/g, "\n");
const indent = (text) => text.split("\n").map((line) => (line === "" ? "" : `\t${line}`)).join("\n");

const stubs = read(join(TESTS, "stubs.luau"));
const library = bundle();
const only = process.argv[2];
const suites = readdirSync(TESTS)
	.filter((name) => name.endsWith(".test.luau"))
	.filter((name) => !only || name.includes(only))
	.sort();

mkdirSync(BUILD, { recursive: true });
let failed = false;

for (const suite of suites) {
	const test = read(join(TESTS, suite));
	const setup = [...test.matchAll(/^-- setup: (.*)$/gm)].map((match) => match[1]).join("\n");
	const harness = [
		stubs,
		setup,
		`local Halcyon = (function()\n${indent(library)}\nend)()`,
		test,
		"Stub.report()",
		"",
	].join("\n\n");
	const path = join(BUILD, suite.replace(".test.luau", ".harness.luau"));
	writeFileSync(path, harness);
	try {
		const output = execFileSync(LUAU, [path], { encoding: "utf8", stdio: ["ignore", "pipe", "pipe"] });
		process.stdout.write(`${suite}: ${output.trim()}\n`);
		if (!/^PASS/m.test(output)) {
			failed = true;
		}
	} catch (error) {
		failed = true;
		process.stdout.write(`${suite}: FAILED\n${error.stdout || ""}${error.stderr || ""}\n`);
	}
}

// The small hubs in examples/ are what people and AI models copy from, so
// each is run whole: with Debug on it must build without an error or a
// warning about an option Halcyon doesn't know, and unload without leaving
// anything on screen. The loader at the top is swapped for the bundle.
const EXAMPLES = join(ROOT, "examples");
const LOADER = /local build, problem = loadstring\(.*\n(?:.*\n){3}local Halcyon = build\(\)\n/;
const examples = readdirSync(EXAMPLES).filter((file) => file.endsWith(".luau") && (!only || file.includes(only))).sort();
for (const name of examples) {
	const source = read(join(EXAMPLES, name));
	if (!LOADER.test(source)) {
		failed = true;
		process.stdout.write(`examples/${name}: FAILED\n  it does not start with the loader the other examples use\n`);
		continue;
	}
	const harness = [
		stubs,
		`local Halcyon = (function()\n${indent(library)}\nend)()`,
		"Halcyon:SetDebug(true)",
		// On its own thread, as in an executor: a key prompt yields.
		`task.spawn(function()\n${indent(source.replace(LOADER, ""))}\nend)`,
		"Stub.advance(1)",
		'Stub.check(#Stub.guis() > 0, "the example puts something on screen")',
		'Stub.equal(table.concat(Stub.warnings, " | "), "", "the example uses no option Halcyon does not know")',
		"Halcyon:Unload()",
		"Stub.advance(1)",
		'Stub.equal(#Stub.guis(), 0, "unloading leaves nothing on screen")',
		"Stub.report()",
		"",
	].join("\n\n");
	const path = join(BUILD, `example-${name.replace(".luau", "")}.harness.luau`);
	writeFileSync(path, harness);
	try {
		const output = execFileSync(LUAU, [path], { encoding: "utf8", stdio: ["ignore", "pipe", "pipe"] });
		process.stdout.write(`examples/${name}: ${output.trim()}\n`);
		if (!/^PASS/m.test(output)) {
			failed = true;
		}
	} catch (error) {
		failed = true;
		process.stdout.write(`examples/${name}: FAILED\n${error.stdout || ""}${error.stderr || ""}\n`);
	}
}

// The translation packs cover every built-in text and nothing stale, the
// option schema covers what the sources read and what LLM.txt says, and the
// bundler's guards still catch what they are for.
if (!only) {
	const problems = [...checkStrings(), ...checkSchema({ docs: process.env.HALCYON_DOCS_CHECK !== "0" }), ...checkTools(), ...checkApi()];
	// The generated reference is only compared once every option is described.
	if (problems.length === 0) {
		problems.push(...checkGenerated());
	}
	process.stdout.write(problems.length === 0 ? "translations, schema, tools and reference: complete\n" : `translations, schema, tools and reference: FAILED\n  ${problems.join("\n  ")}\n`);
	if (problems.length > 0) {
		failed = true;
	}
}

if (suites.length + examples.length === 0) {
	console.error("no test suites matched");
	failed = true;
}
process.exit(failed ? 1 : 0);
