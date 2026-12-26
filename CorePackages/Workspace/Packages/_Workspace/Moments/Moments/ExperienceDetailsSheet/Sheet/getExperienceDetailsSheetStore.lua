local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent
local Signals = require(parent.Signals)
local createExperienceDetailsSheetStore = require(script.Parent.createExperienceDetailsSheetStore)

return Signals.createComputed(createExperienceDetailsSheetStore)