local HttpService = game:GetService("HttpService")
local AppChatNetworking = script:FindFirstAncestor("AppChatNetworking")

local CHAT_PLATFORM_BASE_URL = require(AppChatNetworking.url.CHAT_PLATFORM_BASE_URL)
local default = require(AppChatNetworking.url.HttpRequest).default

return function(callback, conversation_id: string, content: string, replies_to: string?)
	callback = callback or default

	local postBody = HttpService:JSONEncode({
		conversation_id = conversation_id,
		messages = {
			{
				content = content,
				replies_to = replies_to,
			},
		},
	})
	local text = `{CHAT_PLATFORM_BASE_URL}/v1/send-messages`
	return callback(text, "POST", { postBody = postBody })
end