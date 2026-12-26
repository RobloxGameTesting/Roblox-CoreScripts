local VoiceChat = script:FindFirstAncestor("VoiceChat")
local SetVoiceChatOptInStatus = require(VoiceChat.OptInStatus.SetVoiceChatOptInStatus)
local parent = VoiceChat.Parent
local Cryo = require(parent.Cryo)

return function(options, p)
	options = options or {}

	if p.type == SetVoiceChatOptInStatus.name then
		options = Cryo.Dictionary.join(options, { isUserOptIn = p.isUserOptIn })
	end
	return options
end