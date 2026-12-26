local HttpService = game:GetService("HttpService")
local AppChatNetworking = script:FindFirstAncestor("AppChatNetworking")
local parent = AppChatNetworking.Parent

local CHAT_PLATFORM_BASE_URL = require(AppChatNetworking.url.CHAT_PLATFORM_BASE_URL)
local default = require(AppChatNetworking.url.HttpRequest).default
local GetFFlagEnableSocialCards = require(parent.SharedFlags).GetFFlagEnableSocialCards

return function(callback, conversation_id: string, message_ids, p)
	callback = callback or default

	local messages = {}
	for _, message_id in message_ids do
		table.insert(messages, {
			conversation_id = conversation_id,
			message_id = message_id,
		})
	end

	local postBody = HttpService:JSONEncode({
		messages = messages,
		include_reactions = if p and p.include_reactions then true else false,
		include_cards = if GetFFlagEnableSocialCards() then true else false,
	})
	local text = `{CHAT_PLATFORM_BASE_URL}/v1/get-messages`
	return callback(text, "POST", { postBody = postBody })
end