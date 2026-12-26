local NotificationService = game:GetService("NotificationService")
local Players = game:GetService("Players")

local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local RobloxEventReceiver = require(parent.RealtimeDelivery).RobloxEventReceiver
local robloxEventReceiver = RobloxEventReceiver.new(NotificationService)

local getLocalPlayerUserId = require(DataHydration.DataHydrationUtils).getLocalPlayerUserId

local TrustedConnectionStatus = require(DataHydration.TrustedConnections.Enums.TrustedConnectionStatus)

local FFlagAddFriendsPageTrustedFriendRequestSection = require(parent.SharedFlags).FFlagAddFriendsPageTrustedFriendRequestSection

local config = {
	Namespace = "TrustedConnectionNotifications",
	EventTypes = {
		TrustedConnectionCreated = 1,
		TrustedConnectionDeleted = 2,
		TrustedConnectionRequestSent = 3,
		TrustedConnectionRequestAccepted = 4,
		TrustedConnectionRequestIgnored = 5,
	},
}

local function createTrustedConnectionEventListener(callback)
	local lastLocalPlayerUserId = getLocalPlayerUserId()
	local localPlayerChangedConnection = Players:GetPropertyChangedSignal("LocalPlayer")
		:Connect(function()
			local localPlayerUserId = getLocalPlayerUserId()
			if localPlayerUserId ~= lastLocalPlayerUserId then
				lastLocalPlayerUserId = localPlayerUserId
			end
		end)

	local result = robloxEventReceiver:observeEvent(config.Namespace, function(data)
		if not data.Actor or not data.Target or not lastLocalPlayerUserId then
			return
		end

		local actor = tostring(data.Actor)
		local target = tostring(data.Target)
		local text = tostring(lastLocalPlayerUserId)

		if data.EventType == config.EventTypes.TrustedConnectionCreated then
			local v = if actor == text then target else actor
			callback(v, TrustedConnectionStatus.TrustedFriends)
		end

		if data.EventType == config.EventTypes.TrustedConnectionDeleted then
			if text == actor then
				if FFlagAddFriendsPageTrustedFriendRequestSection then
					callback(target, TrustedConnectionStatus.RequestIgnored)
				else
					callback(target, TrustedConnectionStatus.RequestReceived)
				end
			else
				callback(actor, TrustedConnectionStatus.RequestSent)
			end
		end

		if data.EventType == config.EventTypes.TrustedConnectionRequestSent then
			if text == actor then
				callback(target, TrustedConnectionStatus.RequestSent)
			else
				callback(actor, TrustedConnectionStatus.RequestReceived)
			end
		end
	end)

	return function()
		if localPlayerChangedConnection then
			localPlayerChangedConnection:Disconnect()
			localPlayerChangedConnection = nil
		end

		if result then
			result:disconnect()
			localPlayerChangedConnection = nil
		end
	end
end

return createTrustedConnectionEventListener