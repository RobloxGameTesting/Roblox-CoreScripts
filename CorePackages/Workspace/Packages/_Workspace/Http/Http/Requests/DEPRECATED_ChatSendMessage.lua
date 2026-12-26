local HttpService = game:GetService("HttpService")

local Http = script:FindFirstAncestor("Http")
local Url = require(Http.Url)
local RequestTypes = require(Http.RequestTypes)

return function(callback, conversationId, message, decorators, isExperienceInvite: boolean?, userId: number?)
	local postBody = HttpService:JSONEncode({
		conversationId = conversationId,
		message = message,
		decorators = decorators,
		isExperienceInvite = isExperienceInvite,
		userId = userId,
	})

	local text = string.format("%s/send-message", Url.CHAT_URL)

	return callback(text, "POST", { postBody = postBody })
end