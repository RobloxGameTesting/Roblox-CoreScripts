local VoiceChat = script:FindFirstAncestor("VoiceChat")
local parent = VoiceChat.Parent
local Url = require(parent.Http).Url
local HttpService = game:GetService("HttpService")

return function(callback, informedOfBan)
	assert(type(informedOfBan) == "boolean", "PostInformedOfBan request expects informedOfBan to be a boolean")

	local text = string.format("%sv1/moderation/informed-of-ban", Url.VOICE_URL)
	local json = HttpService:JSONEncode({ informedOfBan = informedOfBan })
	return callback(text, "POST", json)
end