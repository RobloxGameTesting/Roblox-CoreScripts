local CrossExperienceVoice = script:FindFirstAncestor("CrossExperienceVoice")

local useBackgroundExperience = require(CrossExperienceVoice.Hooks.useBackgroundExperience)

return function(): boolean
	local backgroundExperience = useBackgroundExperience()
	local jobId = backgroundExperience and backgroundExperience.jobId
	return jobId ~= nil and jobId ~= ""
end