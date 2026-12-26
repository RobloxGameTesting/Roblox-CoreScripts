local VoiceChatService = game:GetService("VoiceChatService")

local voiceVolumeControlsEnableCreatorVoiceVolumeOptOut = game:GetEngineFeature("VoiceVolumeControlsEnableCreatorVoiceVolumeOptOut")

local voiceVolumeControlsCreatorVoiceVolumeOptOutDefaultBehaviorIsEnabled = game:GetEngineFeature("VoiceVolumeControlsCreatorVoiceVolumeOptOutDefaultBehaviorIsEnabled")

local function resolveEnableVoiceVolumeControls(enableVoiceVolumeControls) -- 1 equivalent call inferred from this helper
	if enableVoiceVolumeControls == Enum.RolloutState.Enabled then
		return true
	elseif enableVoiceVolumeControls == Enum.RolloutState.Disabled then
		return false
	end

	return voiceVolumeControlsCreatorVoiceVolumeOptOutDefaultBehaviorIsEnabled
end

local function isCreatorVoiceVolumeControlsEnabled() -- 1 equivalent call inferred from this helper
	if voiceVolumeControlsEnableCreatorVoiceVolumeOptOut then
		return resolveEnableVoiceVolumeControls(VoiceChatService.EnableVoiceVolumeControls) -- inferred equivalent call
	end
	return true
end

local function isVoiceChatVolumeSliderVisible(a: boolean, b: boolean)
	return a and b and isCreatorVoiceVolumeControlsEnabled() -- inferred equivalent call
end
return {
	isCreatorVoiceVolumeControlsEnabled = isCreatorVoiceVolumeControlsEnabled,
	isVoiceChatVolumeSliderVisible = isVoiceChatVolumeSliderVisible,
}