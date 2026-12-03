-- Update entries can carry a feature name (Title) apart from what it does (Text).
local window = Halcyon:CreateWindow({
	Title = "Titles",
	Folder = "Titles",
	SavePreferences = false,
	UpdateLog = {
		Updates = {
			{
				Version = "3.0",
				Title = "Release",
				Entries = {
					{ Kind = "New", Title = "Window:Home", Text = "A ready first tab with your avatar and the game you are in." },
					"A plain line with no title",
				},
			},
		},
	},
})
Stub.flush()

local function labelWith(root, text)
	return Stub.find(root, function(instance)
		return instance:IsA("TextLabel") and instance.Text == text
	end)
end

-- How many labels under `root` read exactly this text.
local function countText(root, text)
	local count = 0
	local function visit(node)
		if node.Text == text then
			count += 1
		end
		for _, child in node:GetChildren() do
			visit(child)
		end
	end
	visit(root)
	return count
end

local tab = window.updateLog.tab
local name = labelWith(tab.page, "Window:Home")
local body = labelWith(tab.page, "A ready first tab with your avatar and the game you are in.")
Stub.check(name ~= nil, "a titled entry shows its feature name")
Stub.check(body ~= nil, "and its description")
Stub.check(name ~= nil and body ~= nil and name ~= body, "the name and the description are separate labels")
Stub.check(name ~= nil and body ~= nil and name.TextSize > body.TextSize, "the name is larger than its description")
Stub.check(labelWith(tab.page, "A plain line with no title") ~= nil, "an entry with no title still shows its line")

local shell = window:Changelog({
	Version = "3.0",
	Entries = { { Kind = "New", Title = "Window:Home", Text = "A ready first tab." } },
	Force = true,
})
Stub.check(shell ~= nil, "the What's new card opens")
local cardName = labelWith(shell.card, "Window:Home")
local cardBody = labelWith(shell.card, "A ready first tab.")
Stub.check(cardName ~= nil and cardBody ~= nil and cardName ~= cardBody, "the card shows the name and description apart too")

Stub.check(Stub.byName(tab.page, "Rule") ~= nil, "each kind is a label over a hairline")
local grouped = window:Changelog({
	Version = "3.1",
	Entries = {
		{ Kind = "New", Title = "Changes", Text = "Grouped under one label per kind." },
		{ Kind = "New", Title = "Window:Tab", Text = "Builds over later frames." },
	},
	Force = true,
})
Stub.equal(countText(grouped.card, "NEW"), 1, "the card gives each kind one label")

window:Unload()
