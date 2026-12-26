local HttpService = game:GetService("HttpService")

local parent = script.Parent.Parent.Parent
local Url = require(parent.Network.Url)

return function(callback, conversationId, message, decorators)
	local postBody = HttpService:JSONEncode({
		conversationId = conversationId,
		message = message,
		decorators = decorators,
	})

	local text = string.format("%s/send-message", Url.CHAT_URL)

	return callback(text, "POST", { postBody = postBody })
end