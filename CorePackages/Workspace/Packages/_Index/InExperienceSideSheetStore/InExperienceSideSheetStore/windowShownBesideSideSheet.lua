local InExperienceSideSheetStore = script:FindFirstAncestor("InExperienceSideSheetStore")
local parent = InExperienceSideSheetStore.Parent

local Signals = require(parent.Signals)

local GetSideSheetStore = require(InExperienceSideSheetStore.Stores.GetSideSheetStore)

local function getWindowShownBesideSideSheet(p)
	return GetSideSheetStore(false).getWindowShownBesideSideSheet(p)
end

local function setWindowShownBesideSideSheet(windowShownBesideSideSheet: string?)
	GetSideSheetStore(false).setWindowShownBesideSideSheet(windowShownBesideSideSheet)
end

return {
	getWindowShownBesideSideSheet = getWindowShownBesideSideSheet,
	setWindowShownBesideSideSheet = setWindowShownBesideSideSheet,
}