local CrossExperienceVoice = script:FindFirstAncestor("CrossExperienceVoice")
local dependencies = require(CrossExperienceVoice.dependencies)

local CrossExperience = dependencies.CrossExperience
local Constants = CrossExperience.Constants
local useVoiceStatus = require(CrossExperienceVoice.Hooks.useVoiceStatus)

return function(): boolean
	local voiceStatus = useVoiceStatus()
	return voiceStatus == Constants.VOICE_STATUS.RCC_CONNECTING
		or voiceStatus == Constants.VOICE_STATUS.RCC_CONNECTED
		or voiceStatus == Constants.VOICE_STATUS.RCC_RECONNECTING
		or voiceStatus == Constants.VOICE_STATUS.VOICE_RECONNECTING
		or voiceStatus == Constants.VOICE_STATUS.VOICE_CONNECTING
end