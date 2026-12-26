local PlayerFeedback = script:FindFirstAncestor("PlayerFeedback")
local parent = PlayerFeedback.Parent
local GetFStringEdpPlayerFeedbackServiceRoute = require(parent.SharedFlags).GetFStringEdpPlayerFeedbackServiceRoute
local Url = require(parent.Http).Url

return function(callback, value: string, value2: string)
	assert(type(value) == "string", "GamesGetPlayerFeedbackMetadata request expects channelId to be a string")
	assert(type(value2) == "string", "GamesGetPlayerFeedbackMetadata request expects assetId to be a string")

	local text = string.format(
		"%s%s/v1/channels/%s/assets/%s",
		Url.APIS_URL,
		GetFStringEdpPlayerFeedbackServiceRoute(),
		value,
		value2
	)
	return callback(text, "GET")
end