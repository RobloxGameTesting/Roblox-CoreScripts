local HttpService = game:GetService("HttpService")
local AppChatNetworking = script:FindFirstAncestor("AppChatNetworking")

local CHAT_PLATFORM_BASE_URL = require(AppChatNetworking.url.CHAT_PLATFORM_BASE_URL)
local default = require(AppChatNetworking.url.HttpRequest).default

return function(callback, p: string)
	callback = callback or default

	local postBody = HttpService:JSONEncode({
		conversation_ids = { p },
	})
	local text = `{CHAT_PLATFORM_BASE_URL}/v1/mark-conversations`
	return callback(text, "POST", { postBody = postBody })
end