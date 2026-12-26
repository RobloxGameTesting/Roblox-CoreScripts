local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local AppChatNetworking = require(parent.AppChatNetworking)
local FFlagAppChatRefreshHistoryOnPush = require(parent.SharedFlags).FFlagAppChatRefreshHistoryOnPush

local ingestMessagePage = require(AppChat.Stores.Ingestion.ingestMessagePage)

local GetConversationMessageListStore =
	if FFlagAppChatRefreshHistoryOnPush then require(AppChat.Stores.GetConversationMessageListStore) else nil

local function fetchMessagePage(p: string, p2: string?)
	return AppChatNetworking.http.GetConversationMessages(nil, p, p2):andThen(function(response)
		local responseBody = response and response.responseBody
		local messages = if responseBody then responseBody.messages or {} else {}
		local ingestedIds = ingestMessagePage(p, messages)
		if FFlagAppChatRefreshHistoryOnPush then
			GetConversationMessageListStore(false).confirmHistoryPage(p, p2, ingestedIds, messages)
		end
		return { response = response, ingestedIds = ingestedIds }
	end)
end

return fetchMessagePage