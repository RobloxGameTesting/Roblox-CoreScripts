local HttpService = game:GetService("HttpService")
local AppChatNetworking = script:FindFirstAncestor("AppChatNetworking")

local CHAT_PLATFORM_BASE_URL = require(AppChatNetworking.url.CHAT_PLATFORM_BASE_URL)
local default = require(AppChatNetworking.url.HttpRequest).default

return function(callback, conversation_id: string, suggestion_types, max_suggestions: number)
	callback = callback or default

	local postBody = HttpService:JSONEncode({
		conversation_id = conversation_id,
		suggestion_types = suggestion_types,
		max_suggestions = max_suggestions,
	})
	local text = `{CHAT_PLATFORM_BASE_URL}/v1/get-suggestions`
	return callback(text, "POST", { postBody = postBody })
end