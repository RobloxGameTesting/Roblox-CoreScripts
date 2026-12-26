local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local AppChatNetworking = require(parent.AppChatNetworking)
local SharedFlags = require(parent.SharedFlags)
local GetFFlagEnableSocialCards = SharedFlags.GetFFlagEnableSocialCards

local Types = require(AppChat.MessageData.Types)

local function buildConversationMessageFromApi(data, conversationId: string)
	return {
		id = data.id,
		type = data.type,
		content = data.content,
		created_at = data.created_at,
		sender_user_id = data.sender_user_id,
		moderation_type = data.moderation_type,
		visibility = data.visibility,
		preview_content = data.preview_content,
		content_to_display = data.content_to_display or data.content,
		replies_to = data.replies_to,
		cards = if GetFFlagEnableSocialCards() then data.cards else nil,
		filtered_for_receivers = data.filtered_for_receivers,
		is_previewable = data.is_previewable,

		conversationId = conversationId,
		stableKey = data.id,
	}
end

return buildConversationMessageFromApi