local PlayerFeedback = script:FindFirstAncestor("PlayerFeedback")
local HttpService = game:GetService("HttpService")
local parent = PlayerFeedback.Parent
local GetFStringEdpPlayerFeedbackServiceRoute = require(parent.SharedFlags).GetFStringEdpPlayerFeedbackServiceRoute
local Url = require(parent.Http).Url

return function(callback, value: string, value2: string, category_type: string, category_option_ids, comment: string)
	assert(type(value) == "string", "PostGamePlayerFeedback request expects channelId to be a string")
	assert(type(value2) == "string", "PostGamePlayerFeedback request expects assetId to be a string")
	assert(type(category_type) == "string", "PostGamePlayerFeedback request expects a valid category type")

	local text = string.format(
		"%s%s/v1/channels/%s/assets/%s/reviews",
		Url.APIS_URL,
		GetFStringEdpPlayerFeedbackServiceRoute(),
		value,
		value2
	)

	local postBody = HttpService:JSONEncode({
		category_type = category_type,
		category_option_ids = category_option_ids,
		comment = comment,
	})

	return callback(text, "POST", { postBody = postBody })
end