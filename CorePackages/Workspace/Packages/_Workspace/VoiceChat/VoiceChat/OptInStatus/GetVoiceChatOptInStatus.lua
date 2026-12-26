local VoiceChat = script:FindFirstAncestor("VoiceChat")
local parent = VoiceChat.Parent
local Url = require(parent.Http).Url

return function(callback)
	local text = string.format("%s/v1/settings/user-opt-in", Url.VOICE_URL)

	return callback(text, "GET")
end