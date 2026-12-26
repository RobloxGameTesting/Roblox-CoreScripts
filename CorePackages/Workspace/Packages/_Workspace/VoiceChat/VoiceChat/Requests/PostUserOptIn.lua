local VoiceChat = script:FindFirstAncestor("VoiceChat")
local parent = VoiceChat.Parent
local HttpService = game:GetService("HttpService")
local Url = require(parent.Http).Url

return function(callback, isUserOptIn, isOptedInThroughUpsell)
	assert(type(isUserOptIn) == "boolean", "UserOptIn request expects isUserOptIn to be a boolean")

	local text = string.format("%sv1/settings/user-opt-in/", Url.VOICE_URL)
	local postBody

	if isOptedInThroughUpsell ~= nil then
		assert(
			type(isOptedInThroughUpsell) == "boolean",
			"UserOptIn request expects isOptedInThroughUpsell to be a boolean"
		)

		postBody = HttpService:JSONEncode({
			isUserOptIn = isUserOptIn,
			isOptedInThroughUpsell = isOptedInThroughUpsell,
		})
	else
		postBody = HttpService:JSONEncode({ isUserOptIn = isUserOptIn })
	end
	return callback(text, "POST", { postBody = postBody })
end