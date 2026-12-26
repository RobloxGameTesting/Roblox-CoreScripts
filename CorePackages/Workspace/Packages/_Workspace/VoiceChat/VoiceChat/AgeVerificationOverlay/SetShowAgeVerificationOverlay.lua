local VoiceChat = script:FindFirstAncestor("VoiceChat")
local parent = VoiceChat.Parent
local makeActionCreator = require(parent.Rodux).makeActionCreator

return makeActionCreator(
	script.Name,
	function(
		universeId,
		isPlaceEnabledForVoice,
		isUniverseEnabledForVoice,
		isVoiceEnabled,
		showVoiceOptInOverlay,
		isUniverseEnabledForAvatarVideo,
		elegibleToSeeVoiceUpsell
	)
		return {
			universeId = universeId,
			isPlaceEnabledForVoice = isPlaceEnabledForVoice,
			isUniverseEnabledForVoice = isUniverseEnabledForVoice,
			isVoiceEnabled = isVoiceEnabled,
			isUniverseEnabledForAvatarVideo = isUniverseEnabledForAvatarVideo,
			showVoiceOptInOverlay = showVoiceOptInOverlay,
			elegibleToSeeVoiceUpsell = elegibleToSeeVoiceUpsell,
		}
	end
)