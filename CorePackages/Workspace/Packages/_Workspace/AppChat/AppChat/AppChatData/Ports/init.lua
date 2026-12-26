local NotificationService = game:GetService("NotificationService")

local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local RobloxEventReceiver = require(parent.RealtimeDelivery).RobloxEventReceiver

local createHttpPort = require(script.createHttpPort)
local createRealtimePort = require(script.createRealtimePort)

return {
	current = {
		http = createHttpPort(nil),
		realtime = createRealtimePort(function()
			return RobloxEventReceiver.new(NotificationService)
		end),
	},
}