local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local React = require(parent.React)

local ChatConversationTelemetryLayer = require(parent.AppChat.ChatConversationTelemetryLayer)

local ExpChatConversationListAdapter = require(script.Parent.Parent.Parent.ConversationList.ExpChatConversationListAdapter)

local function FriendsChatConversationTelemetryProviders(props)
	local conversationId = props.conversationId

	local value = React.useCallback(function()
		local moderationType
		local userPendingStatus
		if conversationId ~= nil and conversationId ~= "" then
			local conversation = ExpChatConversationListAdapter.getConversationStore().getConversation(
				conversationId,
				false
			)
			if conversation ~= nil then
				moderationType = conversation.moderationType
				userPendingStatus = conversation.userPendingStatus
			end
		end
		return {
			conversationId = conversationId,
			moderationType = moderationType,
			userPendingStatus = userPendingStatus,
		}
	end, { conversationId })

	return React.createElement(ChatConversationTelemetryLayer.Provider, { value = value }, props.children)
end

return FriendsChatConversationTelemetryProviders