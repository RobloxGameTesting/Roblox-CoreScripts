local NotificationService = game:GetService("NotificationService")
local Players = game:GetService("Players")

local ProfileCtaService = script:FindFirstAncestor("ProfileCtaService")
local parent = ProfileCtaService.Parent

local RobloxEventReceiver = require(parent.RealtimeDelivery).RobloxEventReceiver
local robloxEventReceiver = RobloxEventReceiver.new(NotificationService)
local DataHydration = require(parent.DataHydration)
local getLocalPlayerUserId = DataHydration.DataHydrationUtils.getLocalPlayerUserId

local Constants = require(script.Parent.Constants)

local function createProfileCTAEventListener(callback)
	local lastLocalPlayerUserId = getLocalPlayerUserId()
	local localPlayerChangedConnection = Players:GetPropertyChangedSignal("LocalPlayer")
		:Connect(function()
			local localPlayerUserId = getLocalPlayerUserId()
			if localPlayerUserId ~= lastLocalPlayerUserId then
				lastLocalPlayerUserId = localPlayerUserId
			end
		end)

	local result = robloxEventReceiver:observeEvent(Constants.FRIENDSHIP_NOTIFICATIONS, function(p)
		if not p.EventArgs or not p.EventArgs.UserId1 or not p.EventArgs.UserId2 then
			return
		end

		local userId
		if tostring(lastLocalPlayerUserId) == tostring(p.EventArgs.UserId1) then
			userId = tostring(p.EventArgs.UserId2)
		else
			userId = tostring(p.EventArgs.UserId1)
		end
		callback(userId)
	end)

	local result2 = robloxEventReceiver:observeEvent(Constants.PRESENCE_BULK_NOTIFICATIONS, function(list)
		if not list or type(list) ~= "table" then
			return
		end
		for _, item in ipairs(list) do
			if item and item.UserId then
				local userId = tostring(item.UserId)
				callback(userId)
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
			result = nil
		end

		if result2 then
			result2:disconnect()
			result2 = nil
		end
	end
end

return createProfileCTAEventListener