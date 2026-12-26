local HttpService = game:GetService("HttpService")
local AppChatNetworking = script:FindFirstAncestor("AppChatNetworking")

local CHAT_PLATFORM_BASE_URL = require(AppChatNetworking.url.CHAT_PLATFORM_BASE_URL)
local default = require(AppChatNetworking.url.HttpRequest).default

return function(callback, conversation_id: string, message_id: string, emote_id: string, current_emote_id: string?)
	callback = callback or default

	local postBody = HttpService:JSONEncode({
		conversation_id = conversation_id,
		message_id = message_id,
		emote_id = emote_id,
		current_emote_id = current_emote_id,
	})
	local text = `{CHAT_PLATFORM_BASE_URL}/v1/set-message-reaction`
	return callback(text, "POST", { postBody = postBody })
end