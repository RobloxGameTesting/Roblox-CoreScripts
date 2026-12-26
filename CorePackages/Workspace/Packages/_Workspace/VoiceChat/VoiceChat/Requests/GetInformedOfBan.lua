local VoiceChat = script:FindFirstAncestor("VoiceChat")
local parent = VoiceChat.Parent
local Url = require(parent.Http).Url

return function(callback)
	local text = string.format("%sv1/moderation/informed-of-ban", Url.VOICE_URL)

	return callback(text, "GET")
end