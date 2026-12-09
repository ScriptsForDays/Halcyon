// Checks the guards in tools/bundle.mjs against small cases, so a change to
// one cannot quietly stop it catching what it is there for.

import { fileURLToPath } from "node:url";
import { misplaced, multilineString, requireCycle } from "./bundle.mjs";

// Luau source, and the line its first string spanning lines starts on.
const STRINGS = [
	['local a = "one line"\nlocal b = `x {if y then `a` else "b"} z`\n', 0],
	["local a = [[one line]]\n", 0],
	["--[[ a comment\nover lines ]]\nlocal a = 1\n", 0],
	["local a = 1\nlocal b = [[two\nlines]]\n", 2],
	['local a = "ends with \\\nmore"\n', 1],
	['local a = "skip \\z\n   space"\n', 1],
	["local t = { `a{b}c`, \"[[\", '--[[' }\nlocal s = [==[x\ny]==]\n", 2],
	['local s = `{ {1, 2}[1] } and {"}"}`\nlocal z = [[a\nb]]', 2],
];

export function checkTools() {
	const problems = [];
	for (const [source, expected] of STRINGS) {
		const found = multilineString(source);
		if (found !== expected) {
			problems.push(`multilineString gave line ${found}, not ${expected}, for ${JSON.stringify(source)}`);
		}
	}
	const loop = requireCycle(new Map([["A", ["B"]], ["B", ["C"]], ["C", ["A"]], ["D", ["A"]]]));
	if (!loop || loop.join(" ") !== "A B C A") {
		problems.push(`requireCycle missed A -> B -> C -> A, and gave ${loop}`);
	}
	if (requireCycle(new Map([["A", ["B", "C"]], ["B", ["C"]], ["C", []]])) !== null) {
		problems.push("requireCycle reported a cycle where two modules share a dependency");
	}
	const upward = misplaced(new Map([["Core/Create", ["Core/Theme", "Elements/Row"]], ["Elements/Row", ["Core/Create", "Overlays/Popup"]], ["Halcyon", ["Window/Window"]]]));
	if (upward.length !== 1 || !upward[0].startsWith("Core/Create requires Elements/Row")) {
		problems.push(`misplaced should report only Core/Create requiring Elements/Row, and gave ${JSON.stringify(upward)}`);
	}
	return problems;
}

if (process.argv[1] === fileURLToPath(import.meta.url)) {
	const problems = checkTools();
	console.log(problems.length === 0 ? "the bundler's guards work" : problems.join("\n"));
	process.exit(problems.length === 0 ? 0 : 1);
}
