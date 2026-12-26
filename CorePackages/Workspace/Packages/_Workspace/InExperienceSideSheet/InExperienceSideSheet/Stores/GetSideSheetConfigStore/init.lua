local InExperienceSideSheet = script:FindFirstAncestor("InExperienceSideSheet")

local parent = InExperienceSideSheet.Parent
local Signals = require(parent.Signals)
local createSideSheetConfigStore = require(script.createSideSheetConfigStore)

return Signals.createComputed(createSideSheetConfigStore)