local VoiceChat = script:FindFirstAncestor("VoiceChat")
local parent = VoiceChat.Parent
local CentralOverlayType = require(parent.RobloxAppEnums).CentralOverlayType
local setCentralOverlay = require(parent.CentralOverlay).Actions.SetCentralOverlay

return function(options)
	return function(object)
		object:dispatch(setCentralOverlay(CentralOverlayType.VerifiedEnableVoice, options or {}))
	end
end