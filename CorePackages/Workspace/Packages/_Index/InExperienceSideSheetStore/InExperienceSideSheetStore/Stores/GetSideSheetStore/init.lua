local InExperienceSideSheetStore = script:FindFirstAncestor("InExperienceSideSheetStore")
local parent = InExperienceSideSheetStore.Parent

local Signals = require(parent.Signals)
local createSideSheetStore = require(script.createSideSheetStore)

return Signals.createComputed(createSideSheetStore)