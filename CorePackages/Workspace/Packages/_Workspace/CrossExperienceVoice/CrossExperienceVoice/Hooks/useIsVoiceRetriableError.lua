local CrossExperienceVoice = script:FindFirstAncestor("CrossExperienceVoice")
local dependencies = require(CrossExperienceVoice.dependencies)

local CrossExperience = dependencies.CrossExperience
local Utils = CrossExperience.Utils
local useVoiceStatus = require(CrossExperienceVoice.Hooks.useVoiceStatus)

return function()
	local voiceStatus = useVoiceStatus()
	return voiceStatus ~= nil and Utils.VoiceStatus.isVoiceRetriableError(voiceStatus)
end