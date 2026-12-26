local VoiceChat = script:FindFirstAncestor("VoiceChat")
local parent = VoiceChat.Parent
local Url = require(parent.Http).Url
local HttpService = game:GetService("HttpService")

return function(callback, modalId)
	assert(type(modalId) == "string", "PostRecordUserSeenGeneralModal request expects modalId to be a string")

	local json = HttpService:JSONEncode({ modalId = modalId })
	local text = string.format("%s/v1/settings/record-user-seen-modal", Url.VOICE_URL)
	return callback(text, "POST", json)
end