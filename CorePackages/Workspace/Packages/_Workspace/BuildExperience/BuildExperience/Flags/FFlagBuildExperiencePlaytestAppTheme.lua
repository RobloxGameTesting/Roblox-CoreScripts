local BuildExperience = script:FindFirstAncestor("BuildExperience")
local SharedFlags = require(BuildExperience.Parent.SharedFlags)

return game:DefineFastFlag("BuildExperiencePlaytestAppTheme", false)
	and SharedFlags.FFlagBuildExperienceLibraryAppTheme
	and SharedFlags.FFlagBuildExperienceLibrary