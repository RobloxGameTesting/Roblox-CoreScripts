local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local AppChatNetworking = require(parent.AppChatNetworking)
local Promise = require(parent.Promise)
local FFlagAppChatRefreshHistoryOnPush = require(parent.SharedFlags).FFlagAppChatRefreshHistoryOnPush

local GetConversationMessageListStore = require(AppChat.Stores.GetConversationMessageListStore)
local ingestOlderMessages = require(AppChat.Stores.Ingestion.ingestOlderMessages)

local function fetchOlderMessages(p: string)
	local conversationMessageListStore = GetConversationMessageListStore(false)
	local metadata = conversationMessageListStore.getMetadata(p, false)
	if metadata and (metadata.isLoading or metadata.fetchedOldest) then
		return Promise.resolve({ response = nil, ingestedIds = {} })
	end

	local nextPageCursor = metadata and metadata.nextPageCursor or nil
	conversationMessageListStore.setLoading(p, true)

	return AppChatNetworking.http.GetConversationMessages(nil, p, nextPageCursor)
		:andThen(function(response)
			local responseBody = response and response.responseBody
			local messages = if responseBody then responseBody.messages or {} else {}
			local next_cursor = if responseBody then responseBody.next_cursor else nil

			local ingestedIds = ingestOlderMessages(p, messages, next_cursor)
			if FFlagAppChatRefreshHistoryOnPush then
				conversationMessageListStore.confirmHistoryPage(p, nextPageCursor, ingestedIds, messages)
			end
			return { response = response, ingestedIds = ingestedIds }
		end)
		:catch(function(err)
			conversationMessageListStore.setLoading(p, false)
			return Promise.reject(err)
		end)
end

return fetchOlderMessages