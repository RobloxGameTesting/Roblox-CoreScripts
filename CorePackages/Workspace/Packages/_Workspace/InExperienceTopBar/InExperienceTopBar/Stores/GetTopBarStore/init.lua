local InExperienceTopBar = script:FindFirstAncestor("InExperienceTopBar")
local parent = InExperienceTopBar.Parent
local Signals = require(parent.Signals)
local createTopBarStore = require(script.createTopBarStore)

return Signals.createComputed(createTopBarStore)