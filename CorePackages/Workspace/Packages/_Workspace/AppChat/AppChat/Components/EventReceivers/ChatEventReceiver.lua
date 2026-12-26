local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local FFlagAppChatMigrateChatEventReceiver = require(parent.SharedFlags).FFlagAppChatMigrateChatEventReceiver
if FFlagAppChatMigrateChatEventReceiver then
	return require(script.Parent.ChatEventReceiver2)
end

local Localization = require(parent.Localization)
local React = require(parent.React)
local RoactNavigation = require(parent.RoactNavigation)
local RoactUtils = require(parent.RoactUtils)
local Cryo = require(parent.Cryo)
local AppChatNetworking = require(parent.AppChatNetworking)

local useCallback = React.useCallback
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useEffect = React.useEffect
local useLocalization = Localization.Hooks.useLocalization
local useMemo = React.useMemo
local useRef = React.useRef
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector

local formFactor = require(parent.FormFactor).Enums.FormFactor
local result = require(AppChat.Logger):new("AppChat.Realtime")

local Conversation = require(AppChat.Models.Conversation)
local ConversationChannels = require(AppChat.Models.ConversationChannels)
local ChangedParticipants = require(AppChat.Conversations.Actions.ChangedParticipants)
local ReceivedUserTyping = require(AppChat.Conversations.Actions.ReceivedUserTyping)
local RemovedConversation = require(AppChat.Conversations.Actions.RemovedConversation)
local RenamedGroupConversation = require(AppChat.Conversations.Actions.RenamedGroupConversation)
local SetConnectionState = require(AppChat.Actions.SetConnectionState)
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
local ChatMigrationTypes = require(script.Parent.ChatMigrationTypes)

local useChatTrustedConnectionsEvents = require(AppChat.Components.EventReceivers.useChatTrustedConnectionsEvents)
local getFFlagDebugUnfilteredThreads = require(parent.SharedFlags).getFFlagDebugUnfilteredThreads

local FFlagRemoveUnusedConnectionStateRoduxSlice = require(parent.SharedFlags).FFlagRemoveUnusedConnectionStateRoduxSlice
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

function ChatEventReceiver(p)
	useEffect(function()
		result:info("ChatEventReceiver mounted")
		return function()
			result:info("ChatEventReceiver unmounted")
		end
	end, {})

	local signalState = useSignalState(GetAppLoadedStore(false).getAppLoaded)
	local items = useSelector(useCallback(function(p)
		return p.ChatAppReducer.Conversations
	end, {}))
	local wide = useSelector(useCallback(function(p)
		return p.FormFactor
	end, {}))
	local result2 = useSelector(useCallback(function(p)
		return p.Users
	end, {}))

	local empty = Cryo.isEmpty(items)
	local localUserId = useLocalUserId()
	local isChatEnabled = useIsChatEnabled()
	local isGroupChatEnabled = useIsGroupChatEnabled()
	local isInExperience = useIsInExperience()

	local dispatch = useDispatch()
	local function fn(id, participants, title, lastUpdated) -- 2 equivalent calls inferred from this helper
		dispatch(ChangedParticipants(id, participants, title, lastUpdated))
	end
	local function fn2() -- 1 equivalent call inferred from this helper
		return dispatch(fetchChatMetadata())
	end

	local function fn3(id) -- 5 equivalent calls inferred from this helper
		return dispatch(fetchLatestConversationDetails(id))
	end
	local function fn4() -- 1 equivalent call inferred from this helper
		dispatch(getAllFriendsAsync())
	end
	local function fn5(id, p, now) -- 4 equivalent calls inferred from this helper
		return dispatch(getNewMessages(id, p, now))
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
	local function fn6(id, id2) -- 2 equivalent calls inferred from this helper
		dispatch(ReceivedUserTyping(id, id2))
	end

	local function fn7() -- 2 equivalent calls inferred from this helper
		dispatch(paginateAndRefreshConversations())
	end

	local function fn8(id) -- 2 equivalent calls inferred from this helper
		dispatch(RemovedConversation(id))
	end
	local function fn9(id, title, isDefaultTitle, lastUpdated) -- 2 equivalent calls inferred from this helper
		dispatch(RenamedGroupConversation(id, title, isDefaultTitle, lastUpdated))
	end
	local function fn10(current) -- 1 equivalent call inferred from this helper
		dispatch(SetConnectionState(current))
	end

	local joined = Cryo.Dictionary.join(v, p)
	local robloxEventReceiver = joined.robloxEventReceiver

	local ref = useRef({})
	local ref2 = useRef(Enum.ConnectionState.Connected)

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
		local result3 = robloxEventReceiver:observeEvent("ChatNotifications", function(chatNotifications, p, _)
			callback("ChatNotifications", chatNotifications.SequenceNumber)
			local kind = chatNotifications.Type or p
			result:info("Received chat notification: {}", kind)

			local conversationId = chatNotifications.ConversationId and tostring(chatNotifications.ConversationId) or ""
			if kind == "RemovedFromConversation" or kind == "ConversationRemoved" then
				fn8(conversationId) -- inferred equivalent call

				local activeConversationId = joined.activeConversationId
				if
					activeConversationId ~= nil
					and tostring(activeConversationId) == conversationId
					and joined.rnBypassActionSignal
				then
					joined.rnBypassActionSignal:fire(RoactNavigation.Actions.navigate({
						routeName = wide == formFactor.WIDE and EnumScreens.EmptyConversation or EnumScreens.ChatLanding,
					}))
				end

				if kind == "RemovedFromConversation" then
					joined.rnBypassActionSignal:fire(RoactNavigation.Actions.navigate({
						routeName = EnumScreens.RoactChatToast,
						params = {
							toastProps = {
								toastContent = { toastTitle = removedFromConversationToastTitle },
							},
						},
					}))
				end
			elseif kind == "ConversationTitleChanged" or kind == "ParticipantAdded" or kind == "ParticipantLeft" then
				task.spawn(function()
					fn3(conversationId):andThen(function(data) -- inferred equivalent call
						local title = data.title
						local lastUpdated = data.lastUpdated

						if kind == "ConversationTitleChanged" then
							fn9(conversationId, title, data.isDefaultTitle, lastUpdated) -- inferred equivalent call
						else
							fn(conversationId, data.participants, title, lastUpdated) -- inferred equivalent call
						end
					end)
						:catch(function(err)
							result:warning(
								`NetworkingChat failure in RobloxEventReceiver->{kind}, Status: {tostring(err)}`
							)
						end)
				end)
			elseif kind == "AddedToConversation" or kind == "NewConversation" then
				if empty then
					result:debug(`Received {kind} event while loading conversation data`)
					return
				end

				task.spawn(function()
					fn3(conversationId):catch(function(err) -- inferred equivalent call
						result:warning(
							`NetworkingChat failure in RobloxEventReceiver->{kind}, Status: {tostring(err)}`
						)
					end)
				end)
			elseif kind == "NewMessage" then
				if
					FFlagAppChatPerfTracking
					and joined.activeConversationId
					and tostring(joined.activeConversationId) == conversationId
				then
					restartMessageReceiveTracking(conversationId)
				end
				fn5(conversationId, false, tick()) -- inferred equivalent call
			elseif kind == "NewMessageBySelf" then
				fn5(conversationId, true, tick()) -- inferred equivalent call
			elseif kind == "ParticipantTyping" then
				fn6(conversationId, tostring(chatNotifications.UserId)) -- inferred equivalent call
			end
		end)

		return function()
			if result3 and result3.disconnect then
				result3:disconnect()
			end
		end
	end, {
		dispatch,
		callback,
		joined.activeConversationId,
		joined.rnBypassActionSignal,
		empty,
		wide,
		result2,
	})

	useEffect(function()
		if not isChatEnabled and joined.activeConversationId and joined.rnBypassActionSignal then
			result:debug("Chat is disabled for our user, navigating away from active conversation")
			joined.rnBypassActionSignal:fire(RoactNavigation.Actions.navigate({
				routeName = wide == formFactor.WIDE and EnumScreens.EmptyConversation or EnumScreens.ChatLanding,
			}))
		end
	end, { isChatEnabled })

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
	end, { isGroupChatEnabled, item })

	useEffect(function()
		local result3 = robloxEventReceiver:observeEvent("FriendshipNotifications", function(friendshipNotifications, _)
			local kind = friendshipNotifications.Type
			result:info("Received friendship notification: {}", kind)

			if kind == "FriendshipCreated" then
				fn7() -- inferred equivalent call
			elseif kind == "FriendshipDestroyed" then
				local v
				if friendshipNotifications.EventArgs then
					local userId1 = tostring(friendshipNotifications.EventArgs.UserId1)
					local userId2 = tostring(friendshipNotifications.EventArgs.UserId2)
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
		end)

		return function()
			if result3 and result3.disconnect then
				result3:disconnect()
			end
		end
	end, {
		dispatch,
		fn7,
		localUserId,
		wide,
		item,
		joined.rnBypassActionSignal,
	})

	useEffect(function()
		local result3 = robloxEventReceiver:observeEvent("ChatMigration", function(chatMigration, _)
			local kind = chatMigration.Type
			result:info("Received chat migration notification: {}", kind)
			local id, id2

			if kind == "ConversationBackfilled" then
				id = chatMigration.ConversationId
				id2 = chatMigration.ChannelId
			elseif kind == "ConversationReset" then
				id = chatMigration.ChannelId
				id2 = chatMigration.ConversationId
			else
				result:warning(`ChatEventReceiver: unknown notification {kind}`)
				return
			end

			dispatch(RemovedConversation(id))
			fn3(id2):catch(function(err) -- inferred equivalent call
				result:warning(
					`NetworkingChat failure in RobloxEventReceiver->{kind}, Status: {tostring(err)}`
				)
			end)

			if
				joined.activeConversationId
				and id
				and tostring(joined.activeConversationId) == id
				and joined.rnBypassActionSignal
			then
				joined.rnBypassActionSignal:fire(RoactNavigation.Actions.navigate({
					routeName = EnumScreens.ChatConversation,
					params = { conversationId = id2 },
				}))
			end
		end)

		return function()
			if result3 and result3.disconnect then
				result3:disconnect()
			end
		end
	end, {
		dispatch,
		joined.activeConversationId,
		joined.rnBypassActionSignal,
		fn3,
	})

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

	useEffect(function()
		local result3 = robloxEventReceiver:observeEvent("signalR", function(current, _, p)
			result:info("SignalR connection state transitioned to {}", tostring(current))

			if not FFlagRemoveUnusedConnectionStateRoduxSlice then
				fn10(current) -- inferred equivalent call
			end
			ref2.current = current

			if
				current == Enum.ConnectionState.Connected
				and p
				and (
					ref.current == nil
					or ref.current.ChatNotifications ~= p.ChatNotifications
					or ref.current.CommunicationChannels ~= p.CommunicationChannels
				)
			then
				result:trace(
					"We missed some messages while we were disconnected. The chat app was previously {}",
					signalState and "loaded" or "unloaded"
				)
				callback3()
			end
		end)

		return function()
			if result3 and result3.disconnect then
				result3:disconnect()
			end
		end
	end, { dispatch, ref2, ref, callback2, signalState })

	useEffect(function()
		local result3 = robloxEventReceiver:observeEvent("CommunicationChannels", function(communicationChannels, _)
			if communicationChannels.ChannelVertical ~= "PlatformChat" then
				return
			end

			if not table.find(CommunicationChannelsTypes.ChannelTypeAllowlist, communicationChannels.ChannelType) then
				return
			end

			result:info("Received channels notification: {}", communicationChannels.Type)

			callback("CommunicationChannels", communicationChannels.SequenceNumber)

			local channelId = communicationChannels.ChannelId

			if
				communicationChannels.Type == "ChannelDeleted"
				or communicationChannels.Type == "RemovedFromChannel"
				or communicationChannels.Type == "ChannelArchived"
			then
				fn8(channelId) -- inferred equivalent call

				local activeConversationId = joined.activeConversationId
				if
					activeConversationId ~= nil
					and tostring(activeConversationId) == communicationChannels.ChannelId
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

				if communicationChannels.Actor.Id ~= tostring(localUserId) then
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
				communicationChannels.Type == "ChannelUpdated"
				or communicationChannels.Type == "ParticipantsAdded"
				or communicationChannels.Type == "ParticipantsRemoved"
			then
				task.spawn(function()
					fn3(channelId):andThen(function(data) -- inferred equivalent call
						local title = data.title
						local lastUpdated = data.lastUpdated

						if communicationChannels.Type == "ChannelUpdated" then
							fn9(channelId, title, data.isDefaultTitle, lastUpdated) -- inferred equivalent call
						else
							fn(channelId, data.participants, title, lastUpdated) -- inferred equivalent call
						end
					end)
						:catch(function(err)
							result:warning(
								`Failure in RobloxEventReceiver->{communicationChannels.Type}, Status: {tostring(err)}`
							)
						end)
				end)
			elseif
				communicationChannels.Type == "AddedToChannel"
				or communicationChannels.Type == "ChannelCreated"
				or communicationChannels.Type == "ChannelMarkedRead"
				or communicationChannels.Type == "ChannelMetadataUpdated" and channelId ~= nil
				or communicationChannels.Type == "ChannelUnarchived"
			then
				if empty then
					result:debug("Received {} event while loading conversation data", communicationChannels.Type)
					return
				end

				task.spawn(function()
					fn3(channelId):andThen(function(data) -- inferred equivalent call
						if
							(
								communicationChannels.Type == "ChannelCreated"
								or communicationChannels.Type == "ChannelUnarchived"
							)
							and data.type == "one_to_one"
						then
							local friendConversationId = ConversationChannels.getFriendConversationId(data.participants)
							if friendConversationId then
								dispatch(FriendConversationCreated({
									newConversationId = data.id,
									oldFriendConversationId = friendConversationId,
								}))

								if joined.activeConversationId == friendConversationId then
									joined.rnBypassActionSignal:fire(RoactNavigation.Actions.navigate({
										routeName = EnumScreens.ChatConversation,
										params = { conversationId = data.id },
									}))
								end
							end
						end
					end)
						:catch(function(err)
							result:warning(
								"Failure in RobloxEventReceiver->{}, Status: {}",
								communicationChannels.Type,
								tostring(err)
							)
						end)
				end)
			elseif
				communicationChannels.Type == "MessageCreated"
				or communicationChannels.Type == "SystemMessageCreated"
			then
				if FFlagAppChatPerfTracking then
					local flag = communicationChannels.Actor.Id == tostring(localUserId)
					if
						not flag
						and joined.activeConversationId
						and tostring(joined.activeConversationId) == channelId
					then
						restartMessageReceiveTracking(channelId)
					end
					fn5(channelId, flag, tick()) -- inferred equivalent call
				else
					fn5(channelId, communicationChannels.Actor.Id == tostring(localUserId), tick()) -- inferred equivalent call
				end
			elseif
				FFlagAppChatEnableReactions
				and not isInExperience
				and communicationChannels.Type == "MessageUpdated"
			then
				handleMessageUpdated(communicationChannels)
			elseif communicationChannels.Type == "ParticipantTyping" and communicationChannels.IsTyping then
				fn6(channelId, communicationChannels.Actor.Id) -- inferred equivalent call
			end
		end)

		return function()
			if result3 and result3.disconnect then
				result3:disconnect()
			end
		end
	end, {
		localUserId,
		robloxEventReceiver,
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
		callback3,
		isInExperience,
	})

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
	useEffect(function()
		local result3 = robloxEventReceiver:observeEvent(
			"ChatModerationTypeEligibility",
			function(chatModerationTypeEligibility, _)
				result:debug("Received ChatModerationTypeEligibility notification")
				local channels_inspected = chatModerationTypeEligibility.channels_inspected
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
			end
		)

		return function()
			if result3 and result3.disconnect then
				result3:disconnect()
			end
		end
	end, { dispatch, joined.activeConversationId, list })

	useEffect(function()
		local result3 = robloxEventReceiver:observeEvent("EligibilityStatusChanged", function(_, _)
			result:info("Received EligibilityStatusChanged notification")

			dispatch(AppChatNetworking.rodux.GetChatLandingModal.API(isInExperience)):catch(function(err)
				result:warning("Error in GetChatLandingModal request. Error: {}", tostring(err))
			end)
		end)

		return function()
			if result3 and result3.disconnect then
				result3:disconnect()
			end
		end
	end, { dispatch })

	useChatTrustedConnectionsEvents({ activeConversationId = joined.activeConversationId })
	return {}
end

return ChatEventReceiver