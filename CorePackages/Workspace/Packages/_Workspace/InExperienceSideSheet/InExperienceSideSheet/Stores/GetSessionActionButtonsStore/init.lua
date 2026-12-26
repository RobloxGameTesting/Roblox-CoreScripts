local InExperienceSideSheet = script:FindFirstAncestor("InExperienceSideSheet")

local parent = InExperienceSideSheet.Parent
local Signals = require(parent.Signals)
local createSessionActionButtonsStore = require(script.createSessionActionButtonsStore)

return Signals.createComputed(createSessionActionButtonsStore)