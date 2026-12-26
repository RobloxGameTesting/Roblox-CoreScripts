local Groups = script:FindFirstAncestor("Groups")
local parent = Groups.Parent
local Signals = require(parent.Signals)
local getSavedEntryIdentifier = require(Groups.Common.getSavedEntryIdentifier)

local function getHeaderEntryIdentifier(p: string, p2)
	return getSavedEntryIdentifier(p, "groupHeader", p2)
end

return getHeaderEntryIdentifier