local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local AppChatNetworking = require(parent.AppChatNetworking)
local FFlagAppChatRefreshHistoryOnPush = require(parent.SharedFlags).FFlagAppChatRefreshHistoryOnPush

local ingestNewerMessages = require(AppChat.Stores.Ingestion.ingestNewerMessages)
local GetConversationMessageListStore = require(AppChat.Stores.GetConversationMessageListStore)

local function fetchNewerMessages(p: string)
	return AppChatNetworking.http.GetConversationMessages(nil, p, nil):andThen(function(response)
		local responseBody = response and response.responseBody
		local messages = if responseBody then responseBody.messages or {} else {}
		local ingestedIds = ingestNewerMessages(p, messages)
		if FFlagAppChatRefreshHistoryOnPush then
			GetConversationMessageListStore(false).confirmHistoryPage(p, nil, ingestedIds, messages)
		end
		return { response = response, ingestedIds = ingestedIds }
	end)
end

return fetchNewerMessages