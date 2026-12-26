local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local SharedFlags = require(parent.SharedFlags)

local FriendsSurfaceVisibility = require(parent.ExpChatShared).FriendsSurfaceVisibility
local GetFriendsChatNavigationStore = require(script.Parent.Parent.Stores.GetFriendsChatNavigationStore)
local GetFriendsChatRealtimeStore = require(script.Parent.Parent.Stores.GetFriendsChatRealtimeStore)
local FriendsChatRealtimeSubscriber = require(script.Parent.FriendsChatRealtimeSubscriber)
local FriendsCountRefetchBridge = require(script.Parent.FriendsCountRefetchBridge)
local FriendsTabUnreadBridge = require(script.Parent.FriendsTabUnreadBridge)
local FriendsChatTabName = require(script.Parent.Parent.FriendsChatTabName)

local FFlagFriendsChatHasFriendsGate = SharedFlags.FFlagFriendsChatHasFriendsGate
local FFlagExpChatCanShowFriendsTab = SharedFlags.FFlagExpChatCanShowFriendsTab

local function FriendsChatEventReceiver(props)
	local friendsChatRealtimeStore = GetFriendsChatRealtimeStore(false)
	local signalState = SignalsReact.useSignalState(friendsChatRealtimeStore.getHasEnteredFriendsTab)

	local signalState2 = SignalsReact.useSignalState(GetFriendsChatNavigationStore(false).getSelectedConversationId)

	React.useEffect(function()
		local visibleConversationId =
			if props.isChatWindowVisible and props.selectedTabName == FriendsChatTabName then signalState2 else nil

		FriendsSurfaceVisibility.setVisibleConversationId(visibleConversationId)

		return function()
			if FriendsSurfaceVisibility.getVisibleConversationId(false) == visibleConversationId then
				FriendsSurfaceVisibility.setVisibleConversationId(nil)
			end
		end
	end, { props.isChatWindowVisible, props.selectedTabName, signalState2 })

	return React.createElement(React.Fragment, nil, {
		unreadBridge = React.createElement(FriendsTabUnreadBridge, {
			setTabUnread = props.setTabUnread,
			selectedTabName = props.selectedTabName,
			isChatWindowVisible = props.isChatWindowVisible,
		}),

		countRefetchBridge = if FFlagFriendsChatHasFriendsGate and FFlagExpChatCanShowFriendsTab
			then React.createElement(FriendsCountRefetchBridge)
			else nil,

		subscriber = if signalState
			then React.createElement(FriendsChatRealtimeSubscriber, {
				onActiveConversationMessageReceived = props.onActiveConversationMessageReceived,
			})
			else nil,
	})
end

return FriendsChatEventReceiver