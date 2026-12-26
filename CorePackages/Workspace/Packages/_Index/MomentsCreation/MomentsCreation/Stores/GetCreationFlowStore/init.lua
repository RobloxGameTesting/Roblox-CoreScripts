local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent
local Signals = require(parent.Signals)
local createCreationFlowStore = require(script.createCreationFlowStore)

return Signals.createComputed(createCreationFlowStore)