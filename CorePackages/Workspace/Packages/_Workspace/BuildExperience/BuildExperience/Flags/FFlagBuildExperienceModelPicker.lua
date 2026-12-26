local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

return require(parent.SharedFlags).FFlagDataHydrationAccountReset
	and require(BuildExperience.Flags.FFlagBuildExperienceUseCommonTextArea)