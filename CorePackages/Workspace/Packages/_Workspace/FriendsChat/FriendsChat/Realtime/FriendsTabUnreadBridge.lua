local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local ExpChatShared = require(parent.ExpChatShared)

local InExperienceAppChatModal = require(parent.AppChat.InExperienceAppChatModal)
local AppChatNetworking = require(parent.AppChatNetworking)
local GetFriendsChatRealtimeStore = require(script.Parent.Parent.Stores.GetFriendsChatRealtimeStore)
local GetFriendsChatNavigationStore = require(script.Parent.Parent.Stores.GetFriendsChatNavigationStore)
local FriendsChatTabName = require(script.Parent.Parent.FriendsChatTabName)

local result = ExpChatShared.Logger:new(script.Name)

local function FriendsTabUnreadBridge(data)
	local setTabUnread = data.setTabUnread
	local selectedTabName = data.selectedTabName
	local isChatWindowVisible = data.isChatWindowVisible
	local friendsChatRealtimeStore = GetFriendsChatRealtimeStore(false)
	local friendsChatNavigationStore = GetFriendsChatNavigationStore(false)
	local signalState = SignalsReact.useSignalState(friendsChatNavigationStore.getEffectiveConversationId)

	local function readHasLocalUnread(): boolean -- 1 equivalent call inferred from this helper
		return next(friendsChatRealtimeStore.getLocalUnreadConversationIds(false)) ~= nil
	end

	local flag = isChatWindowVisible == true and selectedTabName == FriendsChatTabName
	local v = flag and signalState == nil

	React.useEffect(function()
		local function onGlobalCount()
			if flag and (InExperienceAppChatModal.default.unreadCount or 0) > 0 then
				InExperienceAppChatModal:setUnreadCount(0)
				AppChatNetworking.http.ClearGlobalUnreadCount():catch(function(err)
					result:warning(`Failed to clear global unread count: {tostring(err)}`)
				end)
			end

			setTabUnread((InExperienceAppChatModal.default.unreadCount or 0) > 0 or readHasLocalUnread()) -- inferred equivalent call
		end

		onGlobalCount()
		local eventConnection = InExperienceAppChatModal.default.unreadCountSignal.Event:Connect(onGlobalCount)
		return function()
			eventConnection:Disconnect()
		end
	end, { flag, setTabUnread })

	React.useEffect(
		function()
			local effect = Signals.createEffect(function(p)
				local localUnreadConversationIds = friendsChatRealtimeStore.getLocalUnreadConversationIds(p)

				local v2 = flag and signalState ~= nil and localUnreadConversationIds[signalState] == true
				if v2 or v and next(localUnreadConversationIds) ~= nil then
					friendsChatRealtimeStore.clearLocalUnread()
				end
				setTabUnread(
					(InExperienceAppChatModal.default.unreadCount or 0) > 0
						or next(friendsChatRealtimeStore.getLocalUnreadConversationIds(false)) ~= nil
				)
			end)

			return function()
				effect()
			end
		end,
		{
			v,
			flag,
			signalState,
			setTabUnread,
		}
	)

	return nil
end

return FriendsTabUnreadBridge