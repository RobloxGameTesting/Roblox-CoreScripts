local Groups = script:FindFirstAncestor("Groups")
local parent = Groups.Parent
local Signals = require(parent.Signals)
local getSavedEntryIdentifier = require(Groups.Common.getSavedEntryIdentifier)

local function getSidebarEntryIdentifier(p: string, p2)
	return getSavedEntryIdentifier(p, "groupSidebar", p2)
end

return getSidebarEntryIdentifier