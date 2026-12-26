local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Localization = require(parent.Localization)
local React = require(parent.React)
local RealtimeDelivery = require(parent.RealtimeDelivery)
local RoactNavigation = require(parent.RoactNavigation)
local RoactUtils = require(parent.RoactUtils)
local Cryo = require(parent.Cryo)
local AppChatNetworking = require(parent.AppChatNetworking)

local dependencyArray = RoactUtils.Hooks.dependencyArray
local useCallback = React.useCallback
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useEffect = React.useEffect
local useLocalization = Localization.Hooks.useLocalization
local useMemo = React.useMemo
local useRef = React.useRef
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector

local formFactor = require(parent.FormFactor).Enums.FormFactor
local result = require(AppChat.Logger):new("AppChat.Realtime.ChatEventReceiver2")

local Conversation = require(AppChat.Models.Conversation)
local ConversationChannels = require(AppChat.Models.ConversationChannels)
local ChangedParticipants = require(AppChat.Conversations.Actions.ChangedParticipants)
local ReceivedUserTyping = require(AppChat.Conversations.Actions.ReceivedUserTyping)
local RemovedConversation = require(AppChat.Conversations.Actions.RemovedConversation)
local RenamedGroupConversation = require(AppChat.Conversations.Actions.RenamedGroupConversation)
local FriendConversationCreated = require(AppChat.Conversations.Actions.FriendConversationCreated)
local FriendshipDestroyed = require(AppChat.Actions.FriendshipDestroyed)
local useIsChatEnabled = require(AppChat.Hooks.useIsChatEnabled)
local useIsGroupChatEnabled = require(AppChat.Hooks.useIsGroupChatEnabled)
local useIsInExperience = require(AppChat.Hooks.useIsInExperience)

local Messages = require(AppChat.Components.ChatConversation.Messages)
local EnumScreens = require(AppChat.EnumScreens)
local getNewMessages = Messages.Thunks.getNewMessages
local FFlagAppChatPerfTracking = require(AppChat.Flags.FFlagAppChatPerfTracking)
local FFlagAppChatMessageTTIMilestones = require(AppChat.Flags.FFlagAppChatMessageTTIMilestones)
local AppChatPerfTracker = require(AppChat.Telemetry.AppChatPerfTracker)
local paginateAndRefreshConversations = require(AppChat.Conversations.Thunks.paginateAndRefreshConversations)
local fetchChatMetadata = require(AppChat.Conversations.Thunks.fetchChatMetadata)
local fetchLatestConversationDetails = require(AppChat.Conversations.Thunks.fetchLatestConversationDetails)
local getAllFriendsAsync = require(AppChat.Conversations.Thunks.getAllFriendsAsync)
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId
local multiGetConversationDetails = require(AppChat.Conversations.Thunks.multiGetConversationDetails)

local refreshConversationUnfilteredThreadsDetails = require(AppChat.Conversations.Thunks.refreshConversationUnfilteredThreadsDetails)

local CommunicationChannelsTypes = require(script.Parent.CommunicationChannelsTypes)
local handleMessageUpdated = require(script.Parent.handleMessageUpdated)
local UnfilteredThreadsTypes = require(script.Parent.UnfilteredThreadsTypes)
local useChatTrustedConnectionsEvents = require(AppChat.Components.EventReceivers.useChatTrustedConnectionsEvents)
local getFFlagDebugUnfilteredThreads = require(parent.SharedFlags).getFFlagDebugUnfilteredThreads
local FFlagAppChatEnableReactions = require(parent.SharedFlags).FFlagAppChatEnableReactions
local GetAppLoadedStore = require(AppChat.Stores.GetAppLoadedStore)
local useSignalState = require(parent.SignalsReact).useSignalState

local function chunkAndLogString(text)
	local texts = {}
	for i = 1, #text, 800 do
		table.insert(texts, text:sub(i, i + 800 - 1))
	end
	for _, text2 in texts do
		result:debug(text2)
	end
end

local v = { handlesAppShellNotifications = true }

function ChatEventReceiver2(p)
	useEffect(function()
		result:info("ChatEventReceiver2 mounted")
		return function()
			result:info("ChatEventReceiver2 unmounted")
		end
	end, {})

	local signalState = useSignalState(GetAppLoadedStore(false).getAppLoaded)
	local items = useSelector(function(p)
		return p.ChatAppReducer.Conversations
	end)
	local wide = useSelector(function(p)
		return p.FormFactor
	end)

	local empty = Cryo.isEmpty(items)
	local localUserId = useLocalUserId()
	local isChatEnabled = useIsChatEnabled()
	local isGroupChatEnabled = useIsGroupChatEnabled()
	local isInExperience = useIsInExperience()

	local dispatch = useDispatch()
	local function fn(channelId, participants, title, lastUpdated) -- 1 equivalent call inferred from this helper
		dispatch(ChangedParticipants(channelId, participants, title, lastUpdated))
	end
	local function fn2() -- 1 equivalent call inferred from this helper
		return dispatch(fetchChatMetadata())
	end

	local function fn3(channelId) -- 2 equivalent calls inferred from this helper
		return dispatch(fetchLatestConversationDetails(channelId))
	end
	local function fn4() -- 1 equivalent call inferred from this helper
		dispatch(getAllFriendsAsync())
	end
	local function fn5(channelId, p, now) -- 2 equivalent calls inferred from this helper
		return dispatch(getNewMessages(channelId, p, now))
	end

	local function restartMessageReceiveTracking(conversationId: string)
		if not FFlagAppChatPerfTracking then
			return
		end
		local v = { conversationId = tostring(conversationId) }
		if FFlagAppChatMessageTTIMilestones then
			AppChatPerfTracker.cancel(AppChatPerfTracker.Events.MessageReceiveTTI, v)
			AppChatPerfTracker.start(AppChatPerfTracker.Events.MessageReceiveTTI, v)
		else
			AppChatPerfTracker.cancel(AppChatPerfTracker.Events.MessageReceiveToRender, v)
			AppChatPerfTracker.start(AppChatPerfTracker.Events.MessageReceiveToRender, v)
		end
	end
	local function fn6(channelId, id) -- 1 equivalent call inferred from this helper
		dispatch(ReceivedUserTyping(channelId, id))
	end

	local function fn7() -- 2 equivalent calls inferred from this helper
		dispatch(paginateAndRefreshConversations())
	end

	local function fn8(channelId) -- 1 equivalent call inferred from this helper
		dispatch(RemovedConversation(channelId))
	end
	local function fn9(channelId, title, isDefaultTitle, lastUpdated) -- 1 equivalent call inferred from this helper
		dispatch(RenamedGroupConversation(channelId, title, isDefaultTitle, lastUpdated))
	end

	local joined = Cryo.Dictionary.join(v, p)
	local ref = useRef({})

	local localization = useLocalization({
		networkErrorText = "Feature.Toast.NetworkingError.SomethingIsWrong",
		removedFromConversationToastTitle = "Feature.Chat.Message.RemovedFromConversation",
	})
	local networkErrorText = localization.networkErrorText
	local removedFromConversationToastTitle = localization.removedFromConversationToastTitle

	local callback = useCallback(function(key: string, p)
		assert(ref.current, "table")
		ref.current[key] = p
	end, { ref.current })

	local callback2 = useCallback(function()
		if joined.rnBypassActionSignal then
			joined.rnBypassActionSignal:fire(RoactNavigation.Actions.navigate({
				routeName = EnumScreens.RoactChatToast,
				params = {
					toastProps = {
						toastContent = { toastTitle = networkErrorText },
					},
				},
			}))
		end
	end, { joined.rnBypassActionSignal, networkErrorText })

	useEffect(function()
		if not isChatEnabled and joined.activeConversationId and joined.rnBypassActionSignal then
			result:debug("Chat is disabled for our user, navigating away from active conversation")
			joined.rnBypassActionSignal:fire(RoactNavigation.Actions.navigate({
				routeName = wide == formFactor.WIDE and EnumScreens.EmptyConversation or EnumScreens.ChatLanding,
			}))
		end
	end, { isChatEnabled, wide, joined.activeConversationId, joined.rnBypassActionSignal })

	local item = if joined.activeConversationId then items[joined.activeConversationId] else nil
	useEffect(function()
		if not isGroupChatEnabled and item and joined.rnBypassActionSignal and item.type == "group" then
			result:debug(
				"Group chats are disabled and we are navigated to a group chat. Navigating to ChatLanding"
			)
			joined.rnBypassActionSignal:fire(RoactNavigation.Actions.navigate({
				routeName = wide == formFactor.WIDE and EnumScreens.EmptyConversation or EnumScreens.ChatLanding,
			}))
		end
	end, { isGroupChatEnabled, item, wide, joined.rnBypassActionSignal })

	RealtimeDelivery.useRealtimeNamespace(
		"FriendshipNotifications",
		function(p)
			local kind = p.Type
			result:info("Received FriendshipNotifications notification: {}", kind)

			if kind == "FriendshipCreated" then
				fn7() -- inferred equivalent call
			elseif kind == "FriendshipDestroyed" then
				local v
				if p.EventArgs then
					local userId1 = tostring(p.EventArgs.UserId1)
					local userId2 = tostring(p.EventArgs.UserId2)
					if userId1 == localUserId then
						userId1 = "localUserId"
						v = userId2
					end
					if userId2 == localUserId then
						userId2 = "localUserId"
						v = userId1
					end

					dispatch(FriendshipDestroyed({
						userId1 = userId1,
						userId2 = userId2,
					}))
				end

				if
					item
					and item.source == "friends"
					and item.conversationType == Conversation.Type.ONE_TO_ONE_CONVERSATION
					and Cryo.List.findWhere(item.participants, function(participant)
						return participant == v
					end)
				then
					local routeName
					if wide == formFactor.WIDE then
						routeName = EnumScreens.EmptyConversation
					else
						routeName = EnumScreens.ChatLanding
					end
					joined.rnBypassActionSignal:fire(RoactNavigation.Actions.navigate({
						routeName = routeName,
					}))
				end
			end
		end,
		dependencyArray(
			dispatch,
			fn7,
			localUserId,
			wide,
			item,
			joined.rnBypassActionSignal
		)
	)

	local callback3 = useCallback(function()
		if signalState then
			fn2():andThen(function(flag: boolean) -- inferred equivalent call
				if flag then
					result:trace("Chat is enabled for our user, refreshing conversations")
					fn7() -- inferred equivalent call

					task.spawn(function()
						fn4() -- inferred equivalent call
					end)
				else
					result:trace("Chat is disabled for our user, no need to refresh conversations")
				end
			end)
		end
	end, { signalState, fn7, fn4, fn2 })

	RealtimeDelivery.useRealtimeConnectionStateChanged("CommunicationChannels", function(connectionState, flag)
		result:info("CommunicationChannels connection state transitioned to {}", tostring(connectionState))

		if connectionState == Enum.ConnectionState.Disconnected then
			result:info("CommunicationChannels disconnected, show network error toast.")
			callback2()
		elseif connectionState == Enum.ConnectionState.Connected and flag then
			result:trace(
				"We missed some messages while we were disconnected. The chat app was previously {}",
				signalState and "loaded" or "unloaded"
			)
			callback3()
		end
	end, dependencyArray(callback3, signalState, callback2))

	RealtimeDelivery.useRealtimeNamespace(
		"CommunicationChannels",
		function(data)
			if data.ChannelVertical ~= "PlatformChat" then
				return
			end

			if not table.find(CommunicationChannelsTypes.ChannelTypeAllowlist, data.ChannelType) then
				return
			end

			result:info("Received CommunicationChannels notification: {}", data.Type)

			callback("CommunicationChannels", data.SequenceNumber)

			local channelId = data.ChannelId

			if data.Type == "ChannelDeleted" or data.Type == "RemovedFromChannel" or data.Type == "ChannelArchived" then
				fn8(channelId) -- inferred equivalent call

				local activeConversationId = joined.activeConversationId
				if
					activeConversationId ~= nil
					and tostring(activeConversationId) == data.ChannelId
					and joined.rnBypassActionSignal
				then
					local routeName
					if wide == formFactor.WIDE then
						routeName = EnumScreens.EmptyConversation
					else
						routeName = EnumScreens.ChatLanding
					end
					joined.rnBypassActionSignal:fire(RoactNavigation.Actions.navigate({
						routeName = routeName,
					}))
				end

				if data.Actor.Id ~= tostring(localUserId) then
					joined.rnBypassActionSignal:fire(RoactNavigation.Actions.navigate({
						routeName = EnumScreens.RoactChatToast,
						params = {
							toastProps = {
								toastContent = { toastTitle = removedFromConversationToastTitle },
							},
						},
					}))
				end
			elseif
				data.Type == "ChannelUpdated"
				or data.Type == "ParticipantsAdded"
				or data.Type == "ParticipantsRemoved"
			then
				task.spawn(function()
					fn3(channelId):andThen(function(data2) -- inferred equivalent call
						local title = data2.title
						local lastUpdated = data2.lastUpdated

						if data.Type == "ChannelUpdated" then
							fn9(channelId, title, data2.isDefaultTitle, lastUpdated) -- inferred equivalent call
						else
							fn(channelId, data2.participants, title, lastUpdated) -- inferred equivalent call
						end
					end)
						:catch(function(err)
							result:warning(`Failure in RobloxEventReceiver->{data.Type}, Status: {tostring(err)}`)
						end)
				end)
			elseif
				data.Type == "AddedToChannel"
				or data.Type == "ChannelCreated"
				or data.Type == "ChannelMarkedRead"
				or data.Type == "ChannelMetadataUpdated" and channelId ~= nil
				or data.Type == "ChannelUnarchived"
			then
				if empty then
					result:debug("Received {} event while loading conversation data", data.Type)
					return
				end

				task.spawn(function()
					fn3(channelId):andThen(function(data2) -- inferred equivalent call
						if
							(data.Type == "ChannelCreated" or data.Type == "ChannelUnarchived")
							and data2.type == "one_to_one"
						then
							local friendConversationId = ConversationChannels.getFriendConversationId(data2.participants)
							if friendConversationId then
								dispatch(FriendConversationCreated({
									newConversationId = data2.id,
									oldFriendConversationId = friendConversationId,
								}))

								if joined.activeConversationId == friendConversationId then
									joined.rnBypassActionSignal:fire(RoactNavigation.Actions.navigate({
										routeName = EnumScreens.ChatConversation,
										params = { conversationId = data2.id },
									}))
								end
							end
						end
					end)
						:catch(function(err)
							result:warning("Failure in RobloxEventReceiver->{}, Status: {}", data.Type, tostring(err))
						end)
				end)
			elseif data.Type == "MessageCreated" or data.Type == "SystemMessageCreated" then
				if FFlagAppChatPerfTracking then
					local flag = data.Actor.Id == tostring(localUserId)
					if
						not flag
						and joined.activeConversationId
						and tostring(joined.activeConversationId) == channelId
					then
						restartMessageReceiveTracking(channelId)
					end
					fn5(channelId, flag, tick()) -- inferred equivalent call
				else
					fn5(channelId, data.Actor.Id == tostring(localUserId), tick()) -- inferred equivalent call
				end
			elseif FFlagAppChatEnableReactions and not isInExperience and data.Type == "MessageUpdated" then
				handleMessageUpdated(data)
			elseif data.Type == "ParticipantTyping" and data.IsTyping then
				fn6(channelId, data.Actor.Id) -- inferred equivalent call
			end
		end,
		dependencyArray(
			localUserId,
			callback,
			fn8,
			joined.activeConversationId,
			joined.rnBypassActionSignal,
			removedFromConversationToastTitle,
			fn3,
			fn9,
			fn,
			empty,
			fn5,
			fn6,
			isInExperience
		)
	)

	local list = useMemo(function()
		if not items then
			return {}
		end

		local filteredMap = Cryo.List.filterMap(Cryo.Dictionary.values(items), function(p)
			if p and p.id and p.source ~= "friends" then
				return p.id
			end

			return nil
		end)

		return filteredMap
	end, { items })
	RealtimeDelivery.useRealtimeNamespace(
		"ChatModerationTypeEligibility",
		function(p)
			result:debug("Received ChatModerationTypeEligibility notification")
			local channels_inspected = p.channels_inspected
			if not channels_inspected or #channels_inspected == 0 then
				return
			end
			if getFFlagDebugUnfilteredThreads() then
				local v = ""
				for _, v2 in channels_inspected do
					v = `{v}, {v2}`
				end
				chunkAndLogString(`RTN CONVERSATIONS INSPECTED{v}`)
			end

			local filtered = Cryo.List.filter(channels_inspected, function(p)
				return table.find(list, p)
			end)
			if #filtered == 0 then
				result:debug(
					"No filtered existing conversation IDs found in ChatModerationTypeEligibility notification"
				)
				return
			end
			if getFFlagDebugUnfilteredThreads() then
				local v = ""
				for _, v2 in filtered do
					v = `{v}, {v2}`
				end
				chunkAndLogString(`RTN FILTERED CONVERSATIONS{v}`)
			end
			dispatch(multiGetConversationDetails(filtered)):catch(function(err)
				result:warning(
					"NetworkingChat failure in "
						.. "ChatEventReceiver->ChatModerationTypeEligibility->MultiGetConversationDetails, Status: "
						.. tostring(err)
				)
			end)

			if not joined.activeConversationId then
				return
			end
			if table.find(channels_inspected, joined.activeConversationId) then
				dispatch(AppChatNetworking.rodux.GetConversationsParticipantsMetadata.API({ joined.activeConversationId })):catch(function(err)
					result:warning(
						"NetworkingChat failure in "
							.. "ChatEventReceiver->ChatModerationTypeEligibility->GetConversationsParticipantsMetadata, Status: "
							.. tostring(err)
					)
				end)
				dispatch(refreshConversationUnfilteredThreadsDetails(joined.activeConversationId, isInExperience))
			end
		end,
		dependencyArray(dispatch, joined.activeConversationId, list)
	)

	RealtimeDelivery.useRealtimeNamespace(
		"EligibilityStatusChanged",
		function(_)
			result:info("Received EligibilityStatusChanged notification")

			dispatch(AppChatNetworking.rodux.GetChatLandingModal.API(isInExperience)):catch(function(err)
				result:warning(
					"NetworkingChat failure in ChatEventReceiver->EligibilityStatusChanged->GetChatLandingModal request. Status: {}",
					tostring(err)
				)
			end)
		end,
		dependencyArray(dispatch, isInExperience)
	)

	useChatTrustedConnectionsEvents({ activeConversationId = joined.activeConversationId })
	return {}
end

return ChatEventReceiver2