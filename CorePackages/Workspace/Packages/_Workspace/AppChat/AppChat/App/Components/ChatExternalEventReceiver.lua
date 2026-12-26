local AppChat = script:FindFirstAncestor("AppChat")
local FFlagAppChatMigrateChatExternalEventReceiver = require(AppChat.Flags.FFlagAppChatMigrateChatExternalEventReceiver)
if FFlagAppChatMigrateChatExternalEventReceiver then
	return require(script.Parent.ChatExternalEventReceiver2)
end

local parent = AppChat.Parent

local Cryo = require(parent.Cryo)
local DataHydration = require(parent.DataHydration)
local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)

local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useEffect = React.useEffect

local ChatFriendshipDestroyed = require(AppChat.App.Thunks.ChatFriendshipDestroyed)
local ChatFriendshipCreated = require(AppChat.App.Thunks.ChatFriendshipCreated)

local presenceStore = DataHydration.Presence.PresenceStore.get()

local v = { localUserId = 0 }

function ChatExternalEventReceiver(p)
	local joined = Cryo.Dictionary.join(v, p)
	local dispatch = useDispatch()

	useEffect(function()
		local result = joined.robloxEventReceiver:observeEvent(
			"PresenceBulkNotifications",
			function(presenceBulkNotifications)
				local mapped = Cryo.List.map(presenceBulkNotifications, function(presenceBulkNotification)
					return tostring(presenceBulkNotification.UserId)
				end)
				for _, v in mapped do
					presenceStore.RefreshPresenceByUserId(v)
				end
			end
		)

		return function()
			if result and result.disconnect then
				result:disconnect()
			end
		end
	end, { dispatch, joined.robloxEventReceiver })

	useEffect(function()
		local result = joined.robloxEventReceiver:observeEvent(
			"FriendshipNotifications",
			function(friendshipNotifications)
				local localUserId = tostring(joined.localUserId)
				local userId = localUserId == tostring(friendshipNotifications.EventArgs.UserId1)
					and tostring(friendshipNotifications.EventArgs.UserId2)
					or tostring(friendshipNotifications.EventArgs.UserId1)

				if friendshipNotifications.Type == "FriendshipDestroyed" then
					dispatch(ChatFriendshipDestroyed(userId))
				elseif friendshipNotifications.Type == "FriendshipCreated" then
					dispatch(ChatFriendshipCreated(userId))
				end
			end
		)

		return function()
			if result and result.disconnect then
				result:disconnect()
			end
		end
	end, { dispatch, joined.robloxEventReceiver, joined.localUserId })

	return nil
end

return ChatExternalEventReceiver