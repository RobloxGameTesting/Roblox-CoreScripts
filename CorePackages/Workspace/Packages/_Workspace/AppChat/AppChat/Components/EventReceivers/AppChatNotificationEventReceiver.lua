local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local React = require(parent.React)
local RealtimeDelivery = require(parent.RealtimeDelivery)
local AppChatNetworking = require(parent.AppChatNetworking)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useSignalState = require(parent.SignalsReact).useSignalState

local EventNames = require(AppChat.Analytics.EventNames)
local useAnalytics = require(AppChat.Analytics.useAnalytics)
local useRealtimePlatformChat = require(script.Parent.useRealtimePlatformChat)
local useUnreadMessagesDispatch = require(AppChat.Contexts.UnreadMessages.useUnreadMessagesDispatch)
local useChatIsVisible = require(AppChat.Hooks.useChatIsVisible)
local InExperienceAppChatModal = require(AppChat.App.InExperienceAppChatModal)

local GetUnreadMessageCountStore = require(AppChat.Stores.GetUnreadMessageCountStore)

local result = require(AppChat.Logger):new(script.Name)

local function AppChatNotificationEventReceiver(p)
	local analytics = useAnalytics()

	local unreadMessagesDispatch = useUnreadMessagesDispatch()
	local dispatch = useDispatch()
	local signalState = useSignalState(GetUnreadMessageCountStore(false).getUnreadMessageCount)

	local chatIsVisible = useChatIsVisible()
	local state, setState = React.useState(function()
		return InExperienceAppChatModal:getVisible()
	end)

	React.useEffect(function()
		local eventConnection = InExperienceAppChatModal.default.visibilitySignal.Event:Connect(setState)
		setState(InExperienceAppChatModal:getVisible())
		return function()
			eventConnection:Disconnect()
		end
	end, {})

	local v = if p.isInExperience then state else chatIsVisible

	React.useEffect(function()
		result:debug("Fetching conversation metadata to get unread count")

		dispatch(AppChatNetworking.rodux.GetConversationMetadata.API())
			:andThen(function(p2)
				local global_unread_message_count = p2.responseBody.global_unread_message_count
				result:info("Initial unread message count: {}", global_unread_message_count)

				if p.isInExperience then
					InExperienceAppChatModal:markInitialUnreadCountReceived(global_unread_message_count or 0)
				end

				analytics.fireAnalyticsEvent(EventNames.preloadSocialTabDataEvent, {
					unreadConversationCount = global_unread_message_count,
				})
			end)
			:catch(function(err)
				result:error("Failure in GetConversationMetadata. Error: {}", tostring(err))
				analytics.fireAnalyticsEvent(EventNames.preloadSocialTabDataFailedEvent, {})
			end)
	end, { dispatch, analytics })

	React.useEffect(function()
		result:info("Dispatching unread messsage count as {}", signalState)
		unreadMessagesDispatch(signalState)
	end, { unreadMessagesDispatch, signalState })

	useRealtimePlatformChat(function(p)
		if p.Type == "ChannelMetadataUpdated" or p.Type == "ChannelMarkedRead" then
			result:info("Received event {}, fetching conversation metadata to get unread count", p.Type)

			if v then
				result:info("Chat tab is visible during realtime event, calling clear endpoint")
				dispatch(AppChatNetworking.rodux.ClearGlobalUnreadCount.API()):catch(function(err)
					result:error("Failure in ClearGlobalUnreadCount. Error: {}", tostring(err))
				end)
			else
				dispatch(AppChatNetworking.rodux.GetConversationMetadata.API()):catch(function(err)
					result:error("Failure in GetConversationMetadata. Error: {}", tostring(err))
				end)
			end
		end
	end, {
		dispatch,
		v,
	})

	RealtimeDelivery.useRealtimeConnectionStateChanged("CommunicationChannels", function(connectionState, flag)
		if connectionState == Enum.ConnectionState.Connected and flag then
			result:info("Connection re-established, fetching conversation metadata to get unread count")

			if v then
				result:info("Chat tab is visible during connection recovery, calling clear endpoint")
				dispatch(AppChatNetworking.rodux.ClearGlobalUnreadCount.API()):catch(function(err)
					result:error("Failure in ClearGlobalUnreadCount. Error: {}", tostring(err))
				end)
			else
				dispatch(AppChatNetworking.rodux.GetConversationMetadata.API()):catch(function(err)
					result:error("Failure in GetConversationMetadata. Error: {}", tostring(err))
				end)
			end
		end
	end, {
		dispatch,
		v,
	})

	return nil
end

return React.memo(AppChatNotificationEventReceiver)