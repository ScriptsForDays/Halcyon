-- The window's search box: which rows and tabs match, and stepping between
-- them. Window.luau copies these methods onto every window.

local SearchFocus = require("../Overlays/SearchFocus")
local Strings = require("../Core/Strings")

local Search = {}

-- Filters every tab by the query. If the open tab has no match and another
-- does, that one is opened, so a search never ends on an empty page.
function Search:applySearch(query)
	if query ~= nil then
		self.query = string.lower(string.match(query, "^%s*(.-)%s*$"))
	end
	local first
	for _, tab in self.tabs do
		if tab:filter(self.query) > 0 and not first and not tab.Hidden then
			first = tab
		end
	end
	for _, page in self.subPages do
		if page:filter(self.query) > 0 and not first and not page.rootTab.Hidden then
			first = page
		end
	end
	if self.query ~= "" and first and self.selected and self.selected.matches == 0 then
		self:SelectTab(first)
	end
	self.empty.Visible = self.query ~= "" and first == nil
	self:updateMatchCounter()
	self.empty.Text = Strings.get('Nothing matches "{query}".', { query = self.query })
	if self.selected then
		self.selected.page.Visible = not self.empty.Visible
	end
	self:paintTabs()
end

function Search:Search(query)
	self.searchBox.Text = query or ""
end

-- Every row the search matches, tab by tab in navigation order, pages after
-- the tab they belong to.
function Search:searchMatches()
	local matches = {}
	local function collect(tab)
		for _, entry in tab.entries do
			if entry.handle.searchMatched then
				table.insert(matches, { tab = tab, handle = entry.handle })
			end
		end
	end
	for _, tab in self:navOrder() do
		if not tab.Hidden then
			collect(tab)
			for _, page in self.subPages do
				if page.rootTab == tab then
					collect(page)
				end
			end
		end
	end
	return matches
end

-- Moves to the next (step 1) or previous (step -1) matching row: opens its
-- tab or page, scrolls it into view and lights it up.
function Search:JumpToMatch(step)
	local matches = self:searchMatches()
	if #matches == 0 then
		return nil
	end
	local index = self.matchIndex
	index = if index then (index - 1 + (step or 1)) % #matches + 1 else (if (step or 1) < 0 then #matches else 1)
	self.matchIndex = index
	local found = matches[index]
	self:SelectTab(found.tab)
	SearchFocus.reveal(self, found.tab, found.handle)
	self:updateMatchCounter(#matches)
	return found.handle
end

function Search:updateMatchCounter(total)
	local counter = self.searchCounter
	if not counter then
		return
	end
	total = total or #self:searchMatches()
	counter.Visible = self.query ~= "" and total > 0
	counter.Text = if self.matchIndex then Strings.get("{index} of {total}", { index = self.matchIndex, total = total }) else tostring(total)
end

-- Flags ---------------------------------------------------------------------

return Search
