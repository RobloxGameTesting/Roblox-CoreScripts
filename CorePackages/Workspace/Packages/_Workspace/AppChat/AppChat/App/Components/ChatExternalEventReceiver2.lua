local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Cryo = require(parent.Cryo)
local DataHydration = require(parent.DataHydration)
local RealtimeDelivery = require(parent.RealtimeDelivery)
local RoactUtils = require(parent.RoactUtils)

local dependencyArray = RoactUtils.Hooks.dependencyArray
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch

local result = require(AppChat.Logger):new("AppChat.Realtime.ChatExternalEventReceiver2")
local ChatFriendshipDestroyed = require(AppChat.App.Thunks.ChatFriendshipDestroyed)
local ChatFriendshipCreated = require(AppChat.App.Thunks.ChatFriendshipCreated)

local presenceStore = DataHydration.Presence.PresenceStore.get()

local v = { localUserId = 0 }

function ChatExternalEventReceiver2(p)
	local joined = Cryo.Dictionary.join(v, p)
	local dispatch = useDispatch()

	RealtimeDelivery.useRealtimeNamespace("PresenceBulkNotifications", function(p)
		local mapped = Cryo.List.map(p, function(player)
			return tostring(player.UserId)
		end)
		result:info("Received PresenceBulkNotifications, user count: {}.", #mapped)
		if mapped == nil or #mapped == 0 then
			return
		end
		for _, v in mapped do
			presenceStore.RefreshPresenceByUserId(v)
		end
	end, dependencyArray(dispatch))

	RealtimeDelivery.useRealtimeNamespace("FriendshipNotifications", function(p)
		local localUserId = tostring(joined.localUserId)
		local userId
		if localUserId == tostring(p.EventArgs.UserId1) then
			userId = tostring(p.EventArgs.UserId2)
		else
			userId = tostring(p.EventArgs.UserId1)
		end

		result:info("Received FriendshipNotifications: {}, otherUserId: {}.", p.Type, userId)

		if p.Type == "FriendshipDestroyed" then
			dispatch(ChatFriendshipDestroyed(userId))
		elseif p.Type == "FriendshipCreated" then
			dispatch(ChatFriendshipCreated(userId))
		end
	end, dependencyArray(dispatch, joined.localUserId))

	return nil
end

return ChatExternalEventReceiver2