local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local AppChatNetworking = require(parent.AppChatNetworking)
local clearUserSpecificData = require(parent.UserLib).Actions.ClearUserSpecificData

local RemovedConversation = require(AppChat.Conversations.Actions.RemovedConversation)
local GetChatModerationStatusDataHydration = require(AppChat.Stores.GetChatModerationStatusDataHydration)

local FFlagAppChatReactiveFeatureRestrictions = require(parent.SharedFlags).FFlagAppChatReactiveFeatureRestrictions

local function ChatModerationStatusHydrationMiddleware(callback, _)
	return function(data)
		local result = callback(data)

		if data.type == AppChatNetworking.rodux.GetChatModerationStatuses.Succeeded.name then
			local ids = if data.postBody then data.postBody.ids or {} else {}
			GetChatModerationStatusDataHydration(false).ingestResponse(data.responseBody, {
				includeUser = FFlagAppChatReactiveFeatureRestrictions or #ids == 0,
				conversationIds = ids,
			})
		elseif data.type == RemovedConversation.name and data.conversationId then
			GetChatModerationStatusDataHydration(false).setConversationStatusNone(data.conversationId)
		elseif data.type == clearUserSpecificData.name then
			GetChatModerationStatusDataHydration(false).clear()
		end

		return result
	end
end

return ChatModerationStatusHydrationMiddleware