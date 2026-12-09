-- How many changes of each kind a release holds: beside each kind's heading,
-- and on a line under the release's title that stays when it is folded.

local UPDATES = {
	{
		Version = "2.0",
		Title = "Fishing",
		Entries = {
			{ Kind = "New", Title = "Auto cast", Text = "Casts again when the line comes back." },
			{ Kind = "New", Text = "A sell button." },
			{ Kind = "Added", Text = "Rod picker." },
			{ Kind = "Fixed", Text = "The bag no longer opens twice." },
			{ Kind = "Removed", Text = "The old shop tab." },
			"Faster menus",
		},
	},
	{ Version = "1.0", Title = "First release", Entries = { { Kind = "Fixed", Text = "A typo." } } },
}

local window = Halcyon:CreateWindow({ Title = "Counts", Folder = "UpdateCounts", SavePreferences = false, UpdateLog = { Updates = UPDATES } })
Stub.flush()
local log = window.updateLog
local newest, older = log.sections[1], log.sections[2]

-- The words on a release's summary line, in order.
local function summary(section)
	local line = section.root:FindFirstChild("Summary")
	if not line then
		return nil
	end
	local parts = {}
	for _, item in line:GetChildren() do
		if item.Name == "Count" then
			parts[item.LayoutOrder] = item.Number.Text .. " " .. item.Word.Text
		end
	end
	local words = {}
	for index = 1, 8 do
		if parts[index] then
			table.insert(words, parts[index])
		end
	end
	return table.concat(words, ", ")
end

Stub.equal(summary(newest), "4 new, 1 fixed, 1 removed", "the summary counts each kind, with other spellings and plain lines under the kind they mean")
Stub.equal(summary(older), "1 fixed", "a release with one change says so")
Stub.equal(older.collapsed, true, "an older release starts folded")
Stub.check(older.root:FindFirstChild("Summary").Visible, "and its summary still shows while it is folded")
Stub.check(not older.root:FindFirstChild("Summary"):IsDescendantOf(older.rows), "because the summary is not one of the rows that fold away")

-- The count beside each kind's heading.
local function headingCount(section, kind)
	for _, heading in section.rows:GetDescendants() do
		if heading.Name == "Kind" and heading.Label.Text == string.upper(kind) then
			local count = heading:FindFirstChild("Count")
			return count and count.Text
		end
	end
	return nil
end
Stub.equal(headingCount(newest, "New"), "4", "the New heading carries its count")
Stub.equal(headingCount(newest, "Fixed"), "1", "the Fixed heading carries its count")
Stub.equal(headingCount(newest, "Removed"), "1", "the Removed heading carries its count")

-- A release added later is counted too.
window:AddUpdate({ Version = "2.1", Title = "Patch", Entries = { { Kind = "Security", Text = "Keys are checked again each day." }, { Kind = "Improved", Text = "Quicker start." }, { Kind = "Improved", Text = "Smaller file." } } })
Stub.flush()
Stub.equal(summary(log.sections[1]), "2 improved, 1 security", "a release added while the hub runs has its summary, kinds in their usual order")
window:Unload()

-- Counts = false leaves both out.
window = Halcyon:CreateWindow({ Title = "Counts", Folder = "UpdateCountsOff", SavePreferences = false, UpdateLog = { Counts = false, Updates = UPDATES } })
Stub.flush()
Stub.equal(summary(window.updateLog.sections[1]), nil, "Counts = false draws no summary line")
Stub.equal(headingCount(window.updateLog.sections[1], "New"), nil, "and no count beside a heading")

-- The What's new card counts the same way.
local card = window:Changelog({ Version = "2.0", Force = true, Entries = UPDATES[1].Entries })
local dialog
for _, gui in Stub.guis() do
	dialog = dialog or Stub.byName(gui, "Dialog")
end
local counts = {}
for _, heading in dialog:GetDescendants() do
	if heading.Name == "Kind" then
		table.insert(counts, heading.Label.Text .. " " .. heading.Count.Text)
	end
end
Stub.equal(table.concat(counts, ", "), "NEW 4, FIXED 1, REMOVED 1", "the What's new card shows a count beside each kind")
card.Close()
Stub.flush()
local plain = window:Changelog({ Version = "2.0", Force = true, Counts = false, Entries = UPDATES[1].Entries })
for _, gui in Stub.guis() do
	local shown = Stub.byName(gui, "Dialog")
	if shown then
		Stub.check(shown:FindFirstChild("Count", true) == nil, "Counts = false on the card leaves the counts out")
	end
end
plain.Close()
window:Unload()
