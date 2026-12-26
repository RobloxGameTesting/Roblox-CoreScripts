local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Signals = require(parent.Signals)
local createBuildOverflowMenuStore = require(script.createBuildOverflowMenuStore)

return Signals.createComputed(createBuildOverflowMenuStore)