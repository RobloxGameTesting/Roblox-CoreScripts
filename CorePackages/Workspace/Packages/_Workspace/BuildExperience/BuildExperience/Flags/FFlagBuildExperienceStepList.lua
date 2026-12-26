local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

return require(BuildExperience.Flags.FFlagBuildExperienceChainOfThought)
	and require(parent.DataHydration.CreatorAgentChat).FFlagBuildExperienceThoughtStatus
	and require(BuildExperience.Flags.FFlagBuildExperienceToolDisplaySummary)