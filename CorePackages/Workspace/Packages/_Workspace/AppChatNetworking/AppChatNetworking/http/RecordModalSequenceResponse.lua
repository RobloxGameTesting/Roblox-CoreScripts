local HttpService = game:GetService("HttpService")
local AppChatNetworking = script:FindFirstAncestor("AppChatNetworking")

local CHAT_PLATFORM_BASE_URL = require(AppChatNetworking.url.CHAT_PLATFORM_BASE_URL)
local default = require(AppChatNetworking.url.HttpRequest).default
local SharedTypes = require(AppChatNetworking.responses.SharedTypes)

return function(callback, data)
	callback = callback or default

	local postBody = HttpService:JSONEncode({
		action_type = data.actionType,
		modal_sequence = data.modalSequence,
		modal_id = data.modalId,
		modal_variant = data.modalVariant,
		conversation_id = data.conversationId,
		friend_id = data.friendId,
	})
	local text = `{CHAT_PLATFORM_BASE_URL}/v1/record-modal-sequence-response`
	return callback(text, "POST", {
		postBody = postBody,
		maxRetryCount = 0,
	})
end