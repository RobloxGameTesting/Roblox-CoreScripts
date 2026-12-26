local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Cryo = require(parent.Cryo)
local DateTime = require(parent.Time).DateTime
local React = require(parent.React)
local SignalsExperimental = require(parent.SignalsExperimental)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useStore = require(parent.RoactUtils).Hooks.RoactRodux.useStore

local RoactPaginator = require(AppChat.SocialLibraries).RoactPaginator
local ConversationRoduxSeed = require(AppChat.Utils.ConversationRoduxSeed)
local GetConversationStore = require(AppChat.Stores.GetConversationStore)
local GetConversationViewModelStore = require(AppChat.Stores.GetConversationViewModelStore)
local ReceivedConversation = require(AppChat.Conversations.Actions.ReceivedConversation)
local fetchLatestConversationDetails = require(AppChat.Conversations.Thunks.fetchLatestConversationDetails)
local getConversationTimestamp = require(AppChat.Utils.getConversationTimestamp)
local getConversationTitle = require(AppChat.Conversations.getConversationTitle)
local getLastMessageContent = require(AppChat.Conversations.getLastMessageContent)
local getOtherParticipants = require(AppChat.Conversations.getOtherParticipants)
local searchIntroducedConversationIds = require(AppChat.Stores.searchIntroducedConversationIds)
local useConversationSearch = require(AppChat.Hooks.useConversationSearch)
local useChatSearchResultsTelemetry = require(AppChat.Hooks.useChatSearchResultsTelemetry)
local FFlagAppChatSearchSessionTelemetry = require(AppChat.Flags.FFlagAppChatSearchSessionTelemetry)

local FFlagAppChatDerivedConversationLatestActivity = require(AppChat.Flags.FFlagAppChatDerivedConversationLatestActivity)

local v = {}
local v2 = {}

local function toLuaDateTime(lastUpdated) -- 1 equivalent call inferred from this helper
	if typeof(lastUpdated) == "DateTime" then
		return DateTime.fromUnixTimestamp(lastUpdated.UnixTimestamp)
	end
	if type(lastUpdated) == "table" and typeof(lastUpdated.dateTime) == "DateTime" then
		return lastUpdated
	end
	return nil
end

local function getInboxRowFields(id: string)
	if GetConversationStore(false).getConversation(id, false) == nil then
		return nil, nil
	end
	local conversationViewModelStore = GetConversationViewModelStore(false)
	local result = conversationViewModelStore.getUnixTime(id)(false)
	local dateTime = if result ~= nil then DateTime.fromUnixTimestamp(result) else nil
	return dateTime, conversationViewModelStore.getSubtitle(id)(false)
end

local function buildSearchItemList(items, p: string?, flag: boolean)
	local searchItemList = {}
	for _, item in items do
		local v
		if item.otherParticipants == nil then
			v = Cryo.Dictionary.join(item, { otherParticipants = getOtherParticipants(item, p) })
		else
			v = item
		end

		if flag or v.conversationType ~= "MultiUserConversation" then
			local v3 = toLuaDateTime(v.lastUpdated) -- inferred equivalent call
			local lastMessageContent = getLastMessageContent(v) or ""
			if FFlagAppChatDerivedConversationLatestActivity then
				local inboxRowFields, v4 = getInboxRowFields(v.id)
				v3 = inboxRowFields or v3
				lastMessageContent = v4 or lastMessageContent
			end
			table.insert(
				searchItemList,
				Cryo.Dictionary.join(v, {
					title = getConversationTitle(v),
					lastMessageContent = lastMessageContent,
					shortRelativeTime = v3 and getConversationTimestamp(v3),
					longRelativeTime = v3 and v3:GetLongRelativeTime(),
					unixTime = v3 and v3:GetUnixTimestamp(),
					isSearchResult = true,
				})
			)
		end
	end

	return searchItemList
end

local function useConversationSearchListProps(
	p: string?,
	flag: boolean,
	p2: string?,
	flag2: boolean,
	callback,
	p3: string?
)
	local conversationSearch = useConversationSearch(p, flag, p3)
	local dispatch = useDispatch()
	local store = useStore()

	local navigateToConversation = React.useCallback(function(key: string)
		local conversation = GetConversationStore(false).getConversation(key, false)
		local state = store:getState()
		local flag = conversation ~= nil and state.ChatAppReducer.Conversations[key] == nil

		if flag or searchIntroducedConversationIds.has(key) then
			SignalsExperimental.batch(function()
				if flag then
					dispatch(
						ReceivedConversation(ConversationRoduxSeed.normalizeStoreConversationForRodux(conversation))
					)
				end
				searchIntroducedConversationIds.remove(key)
			end)

			if not ConversationRoduxSeed.isFriendsPlaceholderConversationId(key) then
				dispatch(fetchLatestConversationDetails(key))
			end
		end

		if callback ~= nil then
			callback(key)
		end
	end, { dispatch, callback, store })

	local itemList = React.useMemo(function()
		if not conversationSearch.isActive then
			return v
		end

		return buildSearchItemList(conversationSearch.items, p2, flag2)
	end, { conversationSearch.isActive, conversationSearch.items, flag2, p2 })

	if FFlagAppChatSearchSessionTelemetry then
		useChatSearchResultsTelemetry(conversationSearch, #itemList)
	end

	if not conversationSearch.isActive then
		return false, v2
	end

	return true, {
		itemList = itemList,
		conversationsIsFetching = conversationSearch.isFetching,
		isSearchAwaitingResults = conversationSearch.isAwaitingResults,
		oldestConversationIsFetched = conversationSearch.nextCursor == nil,

		[RoactPaginator.loadNext] = function()
			conversationSearch.loadNext()
		end,

		isSearchActive = true,
		navigateToConversation = navigateToConversation,
	}
end

return useConversationSearchListProps