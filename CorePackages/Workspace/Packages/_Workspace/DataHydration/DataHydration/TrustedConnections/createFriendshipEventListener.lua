local NotificationService = game:GetService("NotificationService")
local Players = game:GetService("Players")

local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local RobloxEventReceiver = require(parent.RealtimeDelivery).RobloxEventReceiver
local robloxEventReceiver = RobloxEventReceiver.new(NotificationService)

local getLocalPlayerUserId = require(DataHydration.DataHydrationUtils).getLocalPlayerUserId

local TrustedConnectionStatus = require(DataHydration.TrustedConnections.Enums.TrustedConnectionStatus)

local config = {
	Namespace = "FriendshipNotifications",
	EventTypes = {
		FriendshipCreated = "FriendshipCreated",
		FriendshipDestroyed = "FriendshipDestroyed",
		FriendshipRequested = "FriendshipRequested",
		FriendshipDeclined = "FriendshipDeclined",
	},
}

local function createFriendshipEventListener(callback)
	local lastLocalPlayerUserId = getLocalPlayerUserId()
	local localPlayerChangedConnection = Players:GetPropertyChangedSignal("LocalPlayer")
		:Connect(function()
			local localPlayerUserId = getLocalPlayerUserId()
			if localPlayerUserId ~= lastLocalPlayerUserId then
				lastLocalPlayerUserId = localPlayerUserId
			end
		end)

	local result = robloxEventReceiver:observeEvent(config.Namespace, function(p)
		if not (p.EventArgs and p.EventArgs.UserId1 and p.EventArgs.UserId2 and lastLocalPlayerUserId) then
			return
		end

		local text = tostring(lastLocalPlayerUserId)
		local userId = text == tostring(p.EventArgs.UserId1) and tostring(p.EventArgs.UserId2)
			or tostring(p.EventArgs.UserId1)

		if p.Type == config.EventTypes.FriendshipDestroyed or p.Type == config.EventTypes.FriendshipDeclined then
			callback(userId, TrustedConnectionStatus.NotFriends)
		end
	end)

	return function()
		if localPlayerChangedConnection then
			localPlayerChangedConnection:Disconnect()
			localPlayerChangedConnection = nil
		end

		if result then
			result:disconnect()
			result = nil
		end
	end
end

return createFriendshipEventListener