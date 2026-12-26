local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent
local Players = game:GetService("Players")

local React = require(parent.React)
local RealtimeDelivery = require(parent.RealtimeDelivery)
local ExpChatShared = require(parent.ExpChatShared)

local ConversationChannels = require(parent.AppChat.ConversationChannels)
local fetchNewerMessages = require(parent.AppChat.fetchNewerMessages)
local GetConversationMessageListStore = require(parent.AppChat.GetConversationMessageListStore)

local classifyCommunicationChannelsEvent = require(script.Parent.classifyCommunicationChannelsEvent)
local ExpChatConversationListAdapter = require(script.Parent.Parent.ConversationList.ExpChatConversationListAdapter)
local GetFriendsChatNavigationStore = require(script.Parent.Parent.Stores.GetFriendsChatNavigationStore)
local GetFriendsChatRealtimeStore = require(script.Parent.Parent.Stores.GetFriendsChatRealtimeStore)
local FStringDebugFriendsChatConversationId = require(script.Parent.Parent.Flags.FStringDebugFriendsChatConversationId)

local result = ExpChatShared.Logger:new(script.Name)

local FriendshipNotifications = require(script.Parent.FriendshipNotifications)

local function fetchNewerMessagesSafe(id: string, onActiveConversationMessageReceived)
	local conversation = ExpChatConversationListAdapter.getConversationStore().getConversation(id, false)
	local lastUpdated = conversation and conversation.lastUpdated

	local orderedIdSet = {}
	for _, orderedId in GetConversationMessageListStore(false).getOrderedIds(id, false) do
		orderedIdSet[orderedId] = true
	end

	fetchNewerMessages(id)
		:andThen(function(p)
			local response = p and p.response
			local responseBody = response and response.responseBody
			local messages = if responseBody then responseBody.messages or {} else {}
			local ingestedIds = p and p.ingestedIds
			local friendsChatRealtimeStore = GetFriendsChatRealtimeStore(false)
			local activeConversationId = friendsChatRealtimeStore.getActiveConversationId(false)
			local localPlayer = Players.LocalPlayer
			local hasUnreadMessages = activeConversationId ~= id

			local _, v = ExpChatConversationListAdapter.updateConversationPreviewFromMessages(id, messages, {
				hasUnreadMessages = hasUnreadMessages,
				localUserId = if localPlayer then localPlayer.UserId else 0,
				refreshListOnMissingConversation = true,
				unreadFreshnessLastUpdated = lastUpdated,
			})

			if v then
				friendsChatRealtimeStore.addLocalUnread(id)
			end
			if activeConversationId == id then
				ExpChatConversationListAdapter.markConversationRead(id, true)
				if onActiveConversationMessageReceived ~= nil then
					local found = false
					if ingestedIds ~= nil then
						for _, ingestedId in ingestedIds do
							if not orderedIdSet[ingestedId] then
								found = true
								break
							end
						end
					end
					if found then
						onActiveConversationMessageReceived()
					end
				end
			end
		end)
		:catch(function(err)
			result:warning(`Failed to fetch newer messages for {id}: {tostring(err)}`)
		end)
end

local function getFirstConversationResponse(p) -- 2 equivalent calls inferred from this helper
	local responseBody = if p ~= nil then p.responseBody or p else nil
	local conversations = responseBody and responseBody.conversations
	return if conversations ~= nil then conversations[1] else nil
end

local function updateSelectedFriendPlaceholder(channelId: string, p)
	local firstConversationResponse = getFirstConversationResponse(p) -- inferred equivalent call
	if
		firstConversationResponse == nil
		or firstConversationResponse.source ~= ConversationChannels.Source.Channels
		or firstConversationResponse.type ~= ConversationChannels.Type.OneToOne
		or firstConversationResponse.participant_user_ids == nil
	then
		return
	end

	local friendConversationId = ConversationChannels.getFriendConversationId(firstConversationResponse.participant_user_ids)
	local friendsChatNavigationStore = GetFriendsChatNavigationStore(false)
	if friendsChatNavigationStore.getSelectedConversationId(false) == friendConversationId then
		friendsChatNavigationStore.setSelectedConversationId(firstConversationResponse.id or channelId)
	end
end

local function fetchConversationDetailsSafe(channelId: string, isAddedToChannel: boolean, callback)
	ExpChatConversationListAdapter.fetchConversationDetailsToSignals(channelId)
		:andThen(function(p)
			if isAddedToChannel and getFirstConversationResponse(p) == nil then -- inferred equivalent call
				callback(`new conversation {channelId}`)
				return
			end
			updateSelectedFriendPlaceholder(channelId, p)
		end)
		:catch(function(err)
			result:warning(`Failed to fetch conversation details for {channelId}: {tostring(err)}`)
		end)
end

local function handleRemove(channelId: string) -- 1 equivalent call inferred from this helper
	ExpChatConversationListAdapter.removeConversation(channelId)
	local friendsChatNavigationStore = GetFriendsChatNavigationStore(false)
	if friendsChatNavigationStore.getSelectedConversationId(false) == channelId then
		friendsChatNavigationStore.setSelectedConversationId(nil)
	end
end

local function FriendsChatRealtimeSubscriber(p)
	local onActiveConversationMessageReceived = p.onActiveConversationMessageReceived

	local ref = React.useRef(false)
	local ref2 = React.useRef(0)

	local function requestConversationListRefresh(p: string) -- 1 equivalent call inferred from this helper
		ref.current = true
		ref2.current += 1
		local current = ref2.current

		local function attempt(n: number)
			if ref2.current ~= current then
				return
			end

			local listStatus = ExpChatConversationListAdapter.getConversationStore().getListStatus(false)
			if listStatus.isFetchingConversations == true then
				if n <= 0 then
					ref.current = false
					result:warning(`Gave up refreshing conversation list after {p}: fetch still in flight`)
					return
				end
				task.delay(1, function()
					attempt(n - 1)
				end)
				return
			end

			if not ref.current then
				return
			end
			ref.current = false

			ExpChatConversationListAdapter.fetchConversationListPageToSignals():catch(function(err)
				result:warning(`Failed to refresh conversation list after {p}: {tostring(err)}`)
			end)
		end

		attempt(3)
	end

	RealtimeDelivery.useRealtimeNamespace("CommunicationChannels", function(p)
		local result = classifyCommunicationChannelsEvent(p)
		local channelId = result.channelId
		if channelId == nil then
			return
		end

		if result.kind == "fetchMessage" then
			fetchNewerMessagesSafe(channelId, onActiveConversationMessageReceived)
		elseif result.kind == "removeConversation" then
			handleRemove(channelId) -- inferred equivalent call
		elseif result.kind == "fetchConversationDetails" then
			fetchConversationDetailsSafe(
				channelId,
				p.Type == "AddedToChannel" or p.Type == "ChannelCreated",
				requestConversationListRefresh
			)
		end
	end, {})

	RealtimeDelivery.useRealtimeConnectionStateChanged(
		"CommunicationChannels",
		function(connectionState, flag: boolean)
			if connectionState ~= Enum.ConnectionState.Connected or not flag then
				return
			end
			local activeConversationId = GetFriendsChatRealtimeStore(false).getActiveConversationId(false)
				or FStringDebugFriendsChatConversationId

			if activeConversationId ~= "" then
				fetchNewerMessagesSafe(activeConversationId, onActiveConversationMessageReceived)
			end
		end,
		{}
	)

	RealtimeDelivery.useRealtimeNamespace(FriendshipNotifications.Namespace, function(p)
		if p == nil or p.Type ~= FriendshipNotifications.EventType.Created then
			return
		end
		result:info(`Received friendship notification: {p.Type}`)
		requestConversationListRefresh("friendship update") -- inferred equivalent call
	end, {})

	React.useEffect(function()
		return function()
			ref2.current += 1
		end
	end, {})

	return nil
end

return FriendsChatRealtimeSubscriber