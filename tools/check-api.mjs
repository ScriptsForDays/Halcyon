// Keeps tools/api-docs.luau in step with src/Core/Schema.luau: every option
// the schema lists has a description there, and the file describes nothing
// the schema lacks. The generated docs are built from the two together, so a
// gap in either would be a gap on the page.

import { execFileSync } from "node:child_process";
import { existsSync, mkdirSync, readFileSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { bundle } from "./bundle.mjs";

const ROOT = join(dirname(fileURLToPath(import.meta.url)), "..");
const read = (path) => readFileSync(path, "utf8").replace(/\r\n/g, "\n");
const indent = (text) => text.split("\n").map((line) => (line === "" ? "" : `\t${line}`)).join("\n");

// Runs `script` under luau with the stubs, the library as `Halcyon` and the
// descriptions as `Docs` in scope, and returns what it printed.
export function runWithApi(name, script) {
	const chunk = [
		read(join(ROOT, "tests", "stubs.luau")),
		`local Halcyon = (function()\n${indent(bundle())}\nend)()`,
		`local Docs = (function()\n${indent(read(join(ROOT, "tools", "api-docs.luau")))}\nend)()`,
		script,
		"",
	].join("\n\n");
	mkdirSync(join(ROOT, ".build"), { recursive: true });
	const path = join(ROOT, ".build", `${name}.luau`);
	writeFileSync(path, chunk);
	return execFileSync(process.env.LUAU_BIN || "luau", [path], { encoding: "utf8", maxBuffer: 64 * 1024 * 1024 }).replace(/\r\n/g, "\n");
}

const COMPARE = `
local Schema = Halcyon.Internal.Schema
local problems = {}
local function compare(where, options, described)
	described = described or {}
	for key in options do
		local entry = described[key]
		if type(entry) ~= "table" or type(entry[1]) ~= "string" or entry[1] == "" then
			table.insert(problems, where .. "." .. key .. " has no description in tools/api-docs.luau")
		elseif entry.default ~= nil and type(entry.default) ~= "string" then
			table.insert(problems, where .. "." .. key .. ": default must be text, as it would be written in a hub")
		end
	end
	for key in described do
		if options[key] == nil then
			table.insert(problems, where .. "." .. key .. " is described in tools/api-docs.luau but is not in the schema")
		end
	end
end
for _, name in Schema.tables do
	compare(name, Schema[name], Docs[name])
end
for kind, entry in Schema.elements do
	local described = Docs.elements and Docs.elements[kind]
	if type(described) ~= "table" or type(described.summary) ~= "string" or described.summary == "" then
		table.insert(problems, "elements." .. kind .. " has no summary in tools/api-docs.luau")
	end
	compare("elements." .. kind, entry.options, described and described.options)
end
for kind in (Docs.elements or {}) do
	if not Schema.elements[kind] then
		table.insert(problems, "elements." .. kind .. " is described in tools/api-docs.luau but is not in the schema")
	end
end
table.sort(problems)
print(table.concat(problems, "\\n"))
`;

export function checkApi() {
	if (!existsSync(join(ROOT, "tools", "api-docs.luau"))) {
		return ["tools/api-docs.luau is missing"];
	}
	return runWithApi("check-api", COMPARE).split("\n").filter((line) => line !== "");
}

if (process.argv[1] === fileURLToPath(import.meta.url)) {
	const problems = checkApi();
	console.log(problems.length === 0 ? "every option is described" : problems.join("\n"));
	process.exit(problems.length === 0 ? 0 : 1);
}
