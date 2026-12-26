local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Signals = require(parent.Signals)
local createBuildExperienceRefreshStore = require(script.createBuildExperienceRefreshStore)

return Signals.createComputed(createBuildExperienceRefreshStore)