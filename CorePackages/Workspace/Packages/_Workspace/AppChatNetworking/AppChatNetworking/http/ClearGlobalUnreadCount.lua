local HttpService = game:GetService("HttpService")
local AppChatNetworking = script:FindFirstAncestor("AppChatNetworking")

local CHAT_PLATFORM_BASE_URL = require(AppChatNetworking.url.CHAT_PLATFORM_BASE_URL)
local default = require(AppChatNetworking.url.HttpRequest).default

return function(callback)
	callback = callback or default

	local postBody = HttpService:JSONEncode({})
	local text = `{CHAT_PLATFORM_BASE_URL}/v1/clear-global-unread-count`
	return callback(text, "POST", { postBody = postBody })
end