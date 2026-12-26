local VoiceChat = script:FindFirstAncestor("VoiceChat")
local parent = VoiceChat.Parent
local Url = require(parent.Http).Url

return function(callback, value, value2)
	assert(type(value2) == "string", "GetShowAgeVerificationOverlay request expects placeId to be a string")
	assert(type(value) == "string", "GetShowAgeVerificationOverlay request expects universeId to be a string")

	local text = string.format(
		"%s/v1/settings/verify/show-age-verification-overlay/%s",
		Url.VOICE_URL,
		if value2 ~= "" and value2 ~= nil then value .. "?placeId=" .. value2 else value
	)

	return callback(text, "GET")
end