local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local DataHydration = require(parent.DataHydration)
local AppChatNetworking = require(parent.AppChatNetworking)

local result = require(AppChat.Logger):new(script.Name)
local ingestConversationListPage = require(AppChat.Stores.Ingestion.ingestConversationListPage)
local GetConversationStore = require(AppChat.Stores.GetConversationStore)

local createDataCache = DataHydration.createDataCache
local createDataResolver = DataHydration.createDataResolver

local function getPageId(kind: string?): string? -- 1 equivalent call inferred from this helper
	return (kind == nil or kind == "") and "__initial__" or kind
end

local function getCursorFromPageId(kind: string): string? -- 1 equivalent call inferred from this helper
	return if kind ~= "__initial__" then kind else nil
end

local function isInitialCursor(kind: string?): boolean -- 1 equivalent call inferred from this helper
	return kind == nil or kind == ""
end

local function createConversationPageDataHydrationStore()
	local dataCache = createDataCache(60)
	local conversationStore = GetConversationStore(false)
	local dataResolver = createDataResolver({
		cache = dataCache,
		supportsMultiGet = false,
		queueProcessDelaySec = 0,
		replaceItems = true,
		logError = function(message)
			result:warning(`Failed to fetch AppChat conversation list page: {tostring(message)}`)
			ingestConversationListPage.ingestFailure(conversationStore, message)
		end,
		fetchFn = function(p: string)
			local cursor = getCursorFromPageId(p) -- inferred equivalent call
			return AppChatNetworking.http.GetUserConversations(nil, cursor):andThen(function(p)
				local ingestSuccess = ingestConversationListPage.ingestSuccess(conversationStore, cursor, p)

				return {
					cursor = cursor,
					nextCursor = ingestSuccess.nextCursor,
					conversationCount = ingestSuccess.conversationCount,
				}
			end)
		end,
	})

	local function fetchPage(p: string?)
		local pageId = getPageId(p) -- inferred equivalent call
		local listStatus = conversationStore.getListStatus(false)

		if listStatus.isFetchingConversations == true then
			return dataResolver.getCachedItem(pageId)
		elseif not isInitialCursor(p) and listStatus.isExhausted == true then -- inferred equivalent call
			return dataResolver.getCachedItem(pageId)
		end

		ingestConversationListPage.beginFetch(conversationStore, p)
		return dataResolver.fetchItem(pageId)
	end

	conversationStore.addClearListener(function()
		dataResolver.clear()
	end)

	return {
		fetchPage = fetchPage,
		clear = function()
			dataResolver.clear()
		end,
	}
end

return createConversationPageDataHydrationStore()