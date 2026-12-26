local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local FFlagBuildExperiencePreviewsTab = require(BuildExperience.Flags.FFlagBuildExperiencePreviewsTab)

return require(parent.SharedFlags).FFlagBuildInspirationTab and FFlagBuildExperiencePreviewsTab