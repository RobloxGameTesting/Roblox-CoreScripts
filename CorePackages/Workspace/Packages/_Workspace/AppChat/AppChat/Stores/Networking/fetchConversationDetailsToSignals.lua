local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local AppChatNetworking = require(parent.AppChatNetworking)

local GetConversationStore = require(AppChat.Stores.GetConversationStore)
local getResponseBody = require(AppChat.Stores.Ingestion.getResponseBody)
local ingestConversationListPage = require(AppChat.Stores.Ingestion.ingestConversationListPage)

local function fetchConversationDetailsToSignals(p: string)
	return AppChatNetworking.http.GetConversations(nil, p):andThen(function(p)
		local conversationStore = GetConversationStore(false)
		local responseBody = getResponseBody(p)
		ingestConversationListPage.ingestConversationResponses(conversationStore, responseBody)
		return p
	end)
end

return fetchConversationDetailsToSignals