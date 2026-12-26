local CrossExperienceVoice = script:FindFirstAncestor("CrossExperienceVoice")
local dependencies = require(CrossExperienceVoice.dependencies)

local CrossExperience = dependencies.CrossExperience
local AUDIO_FOCUS_MANAGEMENT = CrossExperience.Constants.AUDIO_FOCUS_MANAGEMENT
local useAudioCurrentContextId = require(CrossExperienceVoice.Hooks.useAudioCurrentContextId)

local CONTEXT_ID = AUDIO_FOCUS_MANAGEMENT.CEV.CONTEXT_ID

return function(): boolean
	local audioCurrentContextId = useAudioCurrentContextId()
	return audioCurrentContextId == CONTEXT_ID
end