local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Signals = require(parent.Signals)

local createBuildHomeTabStore = require(script.createBuildHomeTabStore)

return Signals.createComputed(createBuildHomeTabStore.createBuildHomeTabStore)