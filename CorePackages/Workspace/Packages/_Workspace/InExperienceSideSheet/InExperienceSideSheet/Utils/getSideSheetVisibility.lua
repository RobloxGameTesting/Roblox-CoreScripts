local InExperienceSideSheet = script:FindFirstAncestor("InExperienceSideSheet")
local parent = InExperienceSideSheet.Parent

return require(parent.InExperienceSideSheetStore.getSideSheetVisibility)