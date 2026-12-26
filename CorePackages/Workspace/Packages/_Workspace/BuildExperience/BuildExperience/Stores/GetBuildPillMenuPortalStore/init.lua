local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Signals = require(parent.Signals)

local createBuildPillMenuPortalStore = require(script.createBuildPillMenuPortalStore)

return Signals.createComputed(createBuildPillMenuPortalStore)