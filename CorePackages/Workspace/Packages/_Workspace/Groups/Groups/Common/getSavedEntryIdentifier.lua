local Groups = script:FindFirstAncestor("Groups")
local parent = Groups.Parent
local Signals = require(parent.Signals)
local SduiSharedUtilities = require(parent.SduiSharedUtilities)

local function getSavedEntryIdentifier(p: string, p2: string, p3): string?
	local sduiApiStore = SduiSharedUtilities.getSduiApiStore()

	if sduiApiStore.getRootConfig(p, p3, `{p}_{p2}`) == nil and sduiApiStore.getRootConfig(p, p3, p) ~= nil then
		return nil
	end
	return p2
end

return getSavedEntryIdentifier