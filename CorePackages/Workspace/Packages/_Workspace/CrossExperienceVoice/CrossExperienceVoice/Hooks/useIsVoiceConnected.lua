local CrossExperienceVoice = script:FindFirstAncestor("CrossExperienceVoice")
local dependencies = require(CrossExperienceVoice.dependencies)

local CrossExperience = dependencies.CrossExperience
local Constants = CrossExperience.Constants
local useVoiceStatus = require(CrossExperienceVoice.Hooks.useVoiceStatus)

return function(): boolean
	local voiceStatus = useVoiceStatus()
	return voiceStatus == Constants.VOICE_STATUS.VOICE_CONNECTED
end