local InExperienceSideSheetStore = script:FindFirstAncestor("InExperienceSideSheetStore")
local parent = InExperienceSideSheetStore.Parent

local Signals = require(parent.Signals)

local GetSideSheetStore = require(InExperienceSideSheetStore.Stores.GetSideSheetStore)
local Types = require(InExperienceSideSheetStore.Types)

return function(integrationId: string, p)
	local sideSheetStore = GetSideSheetStore(false)
	if sideSheetStore.getWindowShownBesideSideSheet(p) ~= integrationId then
		return nil
	end
	local claimedWindowArea = sideSheetStore.getClaimedWindowArea(p)
	if claimedWindowArea == nil or claimedWindowArea.integrationId ~= integrationId then
		return nil
	end
	return claimedWindowArea.area
end