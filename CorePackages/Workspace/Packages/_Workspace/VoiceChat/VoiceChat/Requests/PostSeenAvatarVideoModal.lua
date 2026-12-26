local VoiceChat = script:FindFirstAncestor("VoiceChat")
local parent = VoiceChat.Parent
local Url = require(parent.Http).Url

return function(callback)
	local text = string.format("%s/v1/settings/record-user-seen-avatar-video-upsell-modal", Url.VOICE_URL)

	return callback(text, "POST", { postBody = "{}" })
end