local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local RobloxEventReceiver = require(parent.RealtimeDelivery).RobloxEventReceiver

local eventType = {
	Requested = "FriendshipRequested",
	Created = "FriendshipCreated",
	Destroyed = "FriendshipDestroyed",
	Declined = "FriendshipDeclined",
}

local robloxEventReceiver

local function getRobloxEventReceiver() -- 1 equivalent call inferred from this helper
	if robloxEventReceiver == nil then
		robloxEventReceiver = RobloxEventReceiver.new(game:GetService("NotificationService"))
	end
	return robloxEventReceiver
end

local function observe(callback, callback2)
	local result = getRobloxEventReceiver():observeEvent("FriendshipNotifications", function(friendshipNotifications) -- inferred equivalent call
		if type(friendshipNotifications) ~= "table" or friendshipNotifications.Type == nil then
			return
		end

		local eventArgs = friendshipNotifications.EventArgs
		if eventArgs == nil or eventArgs.UserId1 == nil or eventArgs.UserId2 == nil then
			return
		end

		local result = callback()
		local userId1 = tostring(eventArgs.UserId1)
		local userId2 = tostring(eventArgs.UserId2)
		if result == "" or result ~= userId1 and result ~= userId2 then
			return
		end

		callback2({
			eventType = friendshipNotifications.Type,
			otherUserId = if result == userId1 then userId2 else userId1,
			isLocalUserSender = friendshipNotifications.Type == eventType.Requested and result == userId1,
		})
	end)

	return function()
		result:disconnect()
	end
end

return {
	EventType = eventType,
	observe = observe,
}