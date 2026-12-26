local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local DataHydration = require(parent.DataHydration)
local AppChatNetworking = require(parent.AppChatNetworking)
local Signals = require(parent.Signals)
local SignalsExperimental = require(parent.SignalsExperimental)

local result = require(AppChat.Logger):new(script.Name)
local ConversationChannels = require(AppChat.Models.ConversationChannels)
local ingestConversationListPage = require(AppChat.Stores.Ingestion.ingestConversationListPage)
local getResponseBody = require(AppChat.Stores.Ingestion.getResponseBody)
local GetConversationStore = require(AppChat.Stores.GetConversationStore)
local searchIntroducedConversationIds = require(AppChat.Stores.searchIntroducedConversationIds)
local createDataCache = DataHydration.createDataCache
local createDataResolver = DataHydration.createDataResolver

local function isEmptyQuery(query: string?): boolean -- 1 equivalent call inferred from this helper
	return query == nil or query == ""
end

local function getPageId(query: string, cursor: string?): string -- 1 equivalent call inferred from this helper
	local v = (cursor == nil or cursor == "") and "__initial__" or cursor
	return ("%*\0%*"):format(query, v)
end

local function supersedesStoredFriendPlaceholder(conversationStore, conversation): boolean -- 1 equivalent call inferred from this helper
	if
		conversation.source ~= ConversationChannels.Source.Channels
		or conversation.type ~= ConversationChannels.Type.OneToOne
		or conversation.participant_user_ids == nil
	then
		return false
	end

	local friendConversationId = ConversationChannels.getFriendConversationId(conversation.participant_user_ids)
	return conversationStore.getConversation(friendConversationId, false) ~= nil
end

local function collectSearchOnlyIds(conversationStore, responseBody)
	local conversationIds = {}
	if responseBody == nil or responseBody.conversations == nil then
		return conversationIds
	end

	for _, conversation in responseBody.conversations do
		if conversation == nil or conversation.status == "failed" then
			continue
		end

		local conversationId = ConversationChannels.getConversationId(conversation)
		if
			not supersedesStoredFriendPlaceholder(conversationStore, conversation) -- inferred equivalent call
			and (
				conversationStore.getConversation(conversationId, false) == nil
				or searchIntroducedConversationIds.has(conversationId)
			)
		then
			table.insert(conversationIds, conversationId)
		end
	end
	return conversationIds
end

local function getOrderedMatchedIds(responseBody)
	local conversationIds = {}
	if responseBody == nil or responseBody.conversations == nil then
		return conversationIds
	end

	local conversationIdSet = {}
	for _, conversation in responseBody.conversations do
		if conversation == nil or conversation.status == "failed" then
			continue
		end

		local conversationId = ConversationChannels.getConversationId(conversation)
		if not conversationIdSet[conversationId] then
			conversationIdSet[conversationId] = true
			table.insert(conversationIds, conversationId)
		end
	end

	return conversationIds
end

local function createConversationSearchDataHydrationStore()
	local dataCache = createDataCache(30)
	local conversationStore = GetConversationStore(false)

	local dict = {}

	local count = 0

	local signal, fn = Signals.createSignal(0)
	local dict2 = {}
	local fetchPage

	local dataResolver = createDataResolver({
		cache = dataCache,
		supportsMultiGet = false,
		queueProcessDelaySec = 0,
		replaceItems = true,
		logError = function(message)
			result:warning(`Failed to fetch AppChat conversation search page: {tostring(message)}`)
		end,
		fetchFn = function(key: string)
			local entry = dict[key]
			local query = if entry ~= nil then entry.query else ""
			local cursor = if entry ~= nil then entry.cursor else nil
			local placement = if entry ~= nil then entry.placement else nil
			local thisCount = count
			dict2[key] = signal(false)

			local conversations = AppChatNetworking.http.SearchConversations(nil, query, cursor, nil, placement)
			return conversations:andThen(function(p)
				if thisCount ~= count then
					return { matchedConversationIds = {}, nextCursor = nil }
				end

				local responseBody = getResponseBody(p)

				local searchOnlyIds = collectSearchOnlyIds(conversationStore, responseBody)

				SignalsExperimental.batch(function()
					ingestConversationListPage.ingestConversationResponses(conversationStore, responseBody)

					for _, searchOnlyId in searchOnlyIds do
						searchIntroducedConversationIds.add(searchOnlyId)
					end
				end)

				local orderedMatchedIds = getOrderedMatchedIds(responseBody)
				local next_cursor = if responseBody ~= nil then responseBody.next_cursor else nil

				if dict2[key] ~= signal(false) then
					task.defer(function()
						if thisCount == count then
							fetchPage(query, cursor, placement)
						end
					end)
				end

				return {
					matchedConversationIds = orderedMatchedIds,
					nextCursor = if next_cursor == nil or next_cursor == "" then nil else next_cursor,
				}
			end)
		end,
	})

	function fetchPage(query: string, cursor: string?, placement: string?)
		if isEmptyQuery(query) then -- inferred equivalent call
			return nil
		end

		local pageId = getPageId(query, cursor) -- inferred equivalent call
		dict[pageId] = { query = query, cursor = cursor, placement = placement }
		return dataResolver.getAndFetchItem(pageId, function()
			return dict2[pageId] ~= signal(false)
		end)
	end

	local function invalidate()
		fn(signal(false) + 1)
	end

	conversationStore.addClearListener(function()
		count += 1
		dict = {}
		dict2 = {}
		searchIntroducedConversationIds.clear()
		dataResolver.clear()
	end)

	return {
		fetchPage = fetchPage,
		getInvalidationGeneration = signal,
		invalidate = invalidate,
	}
end

return Signals.createComputed(createConversationSearchDataHydrationStore)