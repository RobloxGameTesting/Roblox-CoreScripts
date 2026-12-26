local CrossExperienceVoice = script:FindFirstAncestor("CrossExperienceVoice")

local useCrossExperienceVoice = require(CrossExperienceVoice.Hooks.useCrossExperienceVoice)
local FFlagEnableCEVForceInitialize = require(CrossExperienceVoice.Flags).FFlagEnableCEVForceInitialize

local function CrossExperienceVoiceComponent()
	useCrossExperienceVoice({
		handleRCCConnectionTimeout = nil,
		forceInitializeStoreOnMount = if FFlagEnableCEVForceInitialize then true else nil,
	})
	return nil
end

return CrossExperienceVoiceComponent