# Asking an AI to build your hub

An AI model writes a working Halcyon hub when it has read Halcyon's reference first. Without it, it tends to write another library's calls from memory. Paste one of these before your own request.

## Any assistant that can open links

```text
Build this with the Halcyon UI library for Roblox. Before writing any code, read
https://raw.githubusercontent.com/ScriptsForDays/Halcyon/main/LLM.txt
and follow its Rules section. Use only options and methods listed there. Start from
https://raw.githubusercontent.com/ScriptsForDays/Halcyon/main/examples/minimal.luau
and keep its shape: load the library, make the window, build tabs, SettingsTab, OnUnload cleanup, LoadAutoload last.
Put Debug = true on CreateWindow while we work.

What I want:
```

Then say what the hub is for: the game, the features, and what each one should do in the game.

## An assistant that cannot open links

Download [LLM.txt](../LLM.txt) and attach it, or paste it in, then use the same prompt with "read the attached LLM.txt" in place of the link.

## When something is wrong

Run the hub with `Debug = true` and paste the lines that start with `[Halcyon debug]` back to the assistant. Each one names the option or call Halcyon didn't recognise and usually the one that was meant. Errors from your own callbacks show under the row that failed and are listed by `Window:ErrorsPanel()`.

## What the assistant should not do

- Add a toggle for something only the game's server can change (currency, items, levels). A switch that changes nothing is worse than no switch.
- Send a notification for every toggle.
- Set a look on each control one by one. One `Preset`, or one `Styles` table on the window, is enough.
- Describe the key prompt as protection. It runs on the player's machine.
