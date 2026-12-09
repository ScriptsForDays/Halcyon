-- The kinds of change a release can list, in the order they are shown, with
-- the colour and icon each takes. The update log and the What's new card both
-- read them here, so the two cannot disagree about a kind.

local Schema = require("./Schema")

local UpdateKinds = {
	order = { "New", "Improved", "Fixed", "Removed", "Security" },
	roles = { New = "accent", Improved = "info", Fixed = "success", Removed = "danger", Security = "warning" },
	icons = { New = "plus", Improved = "zap", Fixed = "wrench", Removed = "trash-2", Security = "shield-check" },
}

-- Other words for the same kinds, as changelogs elsewhere write them.
local ALSO = {
	added = "New",
	add = "New",
	feature = "New",
	changed = "Improved",
	change = "Improved",
	updated = "Improved",
	update = "Improved",
	fix = "Fixed",
	bugfix = "Fixed",
	remove = "Removed",
	deleted = "Removed",
}
for _, kind in UpdateKinds.order do
	ALSO[string.lower(kind)] = kind
end

-- The kind a hub's word means. A word Halcyon doesn't know counts as New,
-- so the change still shows, and Debug says which word it was.
function UpdateKinds.resolve(kind)
	if kind == nil then
		return "New"
	end
	local known = ALSO[string.lower(tostring(kind))]
	if not known then
		Schema.warn(`update entry: unknown Kind "{tostring(kind)}"; shown as New. Kinds are {table.concat(UpdateKinds.order, ", ")}.`)
	end
	return known or "New"
end

-- A release's Entries as { Kind, Title, Text } tables. A plain string is a
-- New change; an entry with no Text is left out.
function UpdateKinds.entries(entries)
	local list = {}
	for _, entry in entries or {} do
		if type(entry) == "string" then
			table.insert(list, { Kind = "New", Text = entry })
		elseif type(entry) == "table" and entry.Text then
			table.insert(list, {
				Kind = UpdateKinds.resolve(entry.Kind),
				Title = if entry.Title then tostring(entry.Title) else nil,
				Text = tostring(entry.Text),
			})
		end
	end
	return list
end

-- How many of those entries there are of each kind, as a list in the usual
-- order: { { kind = "New", count = 4 }, ... }. Kinds with none are left out.
function UpdateKinds.counts(entries)
	local byKind = {}
	for _, entry in entries do
		byKind[entry.Kind] = (byKind[entry.Kind] or 0) + 1
	end
	local list = {}
	for _, kind in UpdateKinds.order do
		if byKind[kind] then
			table.insert(list, { kind = kind, count = byKind[kind] })
		end
	end
	return list
end

return UpdateKinds
