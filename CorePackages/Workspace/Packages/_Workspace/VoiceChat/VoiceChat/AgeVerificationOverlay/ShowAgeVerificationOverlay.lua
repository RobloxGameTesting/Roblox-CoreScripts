local VoiceChat = script:FindFirstAncestor("VoiceChat")
local SetShowAgeVerificationOverlay = require(VoiceChat.AgeVerificationOverlay.SetShowAgeVerificationOverlay)
local parent = VoiceChat.Parent
local Cryo = require(parent.Cryo)

return function(options, data)
	options = options or {}

	if data.type == SetShowAgeVerificationOverlay.name then
		options = Cryo.Dictionary.join(options, data.universeId ~= nil and {
			[data.universeId] = {
				universeId = data.universeId,
				isPlaceEnabledForVoice = data.isPlaceEnabledForVoice,
				showVoiceOptInOverlay = data.showVoiceOptInOverlay,
				isUniverseEnabledForVoice = data.isUniverseEnabledForVoice,
				isVoiceEnabled = data.isVoiceEnabled,
				isUniverseEnabledForAvatarVideo = data.isUniverseEnabledForAvatarVideo,
				elegibleToSeeVoiceUpsell = data.elegibleToSeeVoiceUpsell,
			},
		} or {})
	end
	return options
end