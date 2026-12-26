local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Signals = require(parent.Signals)
local createConversationStore = require(AppChat.Stores.GetConversationStore.createConversationStore)

local createConversationViewModelStore = require(AppChat.Stores.GetConversationViewModelStore.createConversationViewModelStore)
local getConversationIds = require(AppChat.Utils.getConversationIds)
local searchIntroducedConversationIds = require(AppChat.Stores.searchIntroducedConversationIds)
local FFlagAppChatAnyServerSideConversationSearch = require(AppChat.Flags.FFlagAppChatAnyServerSideConversationSearch)

local FFlagAppChatDerivedConversationLatestActivity = require(AppChat.Flags.FFlagAppChatDerivedConversationLatestActivity)

local function getLastUpdatedUnixTime(p) -- 2 equivalent calls inferred from this helper
	local lastUpdated = p.lastUpdated
	if lastUpdated == nil then
		return nil
	end
	if typeof(lastUpdated) == "DateTime" then
		return lastUpdated.UnixTimestamp
	end
	if type(lastUpdated) == "table" and lastUpdated.GetUnixTimestamp ~= nil then
		return lastUpdated:GetUnixTimestamp()
	end
	return nil
end

local function compareConversations(p, p2, p3: number?, p4: number?): boolean -- 2 equivalent calls inferred from this helper
	if p3 ~= nil and p4 ~= nil then
		return p3 > p4
	elseif p3 == nil and p4 == nil then
		return string.lower(p.title or "") < string.lower(p2.title or "")
	end
	return p3 ~= nil
end

local function compareByServerLastUpdated(a, b)
	return compareConversations(a, b, getLastUpdatedUnixTime(a), getLastUpdatedUnixTime(b)) -- inferred equivalent call
end

local function sortByLatestActivity(conversations, p, p2)
	local byId = {}
	for _, conversation in conversations do
		byId[conversation.id] = p.getUnixTime(conversation.id)(p2)
	end
	table.sort(conversations, function(a, b)
		return compareConversations(a, b, byId[a.id], byId[b.id]) -- inferred equivalent call
	end)
end

local function containsAllFrozenConversations(conversationIds, currentConversationIds): boolean
	for _, currentConversationId in currentConversationIds do
		if table.find(conversationIds, currentConversationId) == nil then
			return false
		end
	end
	return true
end

local function excludeSearchIntroduced(conversations)
	local conversations2 = {}
	for _, conversation in conversations do
		if not searchIntroducedConversationIds.has(conversation.id) then
			table.insert(conversations2, conversation)
		end
	end
	return conversations2
end

local function getSortedConversations(data, p, p2) -- 1 equivalent call inferred from this helper
	local conversations = data.getConversations(p2)
	if FFlagAppChatAnyServerSideConversationSearch then
		conversations = excludeSearchIntroduced(conversations)
	end
	if FFlagAppChatDerivedConversationLatestActivity then
		sortByLatestActivity(conversations, p, p2)
		return conversations
	end
	table.sort(conversations, compareByServerLastUpdated)
	return conversations
end

local function createConversationListStore(data, p)
	local currentConversationIds
	local signal, fn = Signals.createSignal(false)

	data.addClearListener(function()
		currentConversationIds = nil
		fn(false)
	end)

	local function getOrderedConversationIds(p2)
		local sortedConversations = getSortedConversations(data, p, p2) -- inferred equivalent call
		local conversationIds = getConversationIds(sortedConversations)

		if signal(p2) == true and currentConversationIds ~= nil then
			if #conversationIds == 0 then
				currentConversationIds = nil
				return {}
			end

			if not containsAllFrozenConversations(conversationIds, currentConversationIds) then
				currentConversationIds = conversationIds
				return conversationIds
			end
			return currentConversationIds
		end

		currentConversationIds = conversationIds
		return conversationIds
	end

	local function getConversations(p)
		local conversations = {}
		for _, orderedConversationId in getOrderedConversationIds(p) do
			local conversation = data.getConversation(orderedConversationId, p)
			if conversation ~= nil then
				table.insert(conversations, conversation)
			end
		end
		return conversations
	end

	local function getListStatus(p)
		return data.getListStatus(p)
	end

	local function setLatestMessagesFetching(latestMessagesFetching: boolean)
		fn(latestMessagesFetching)
	end

	return {
		getOrderedConversationIds = getOrderedConversationIds,
		getConversations = getConversations,
		getListStatus = getListStatus,
		setLatestMessagesFetching = setLatestMessagesFetching,
	}
end

return createConversationListStore