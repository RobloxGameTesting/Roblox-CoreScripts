local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

return game:DefineFastFlag("BuildChatAttachmentsInComposer", false)
	and require(BuildExperience.Flags.FFlagBuildExperienceUseCommonTextArea)
	and require(parent.SharedFlags).FFlagComposerHeader