local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local RealtimeDelivery = require(parent.RealtimeDelivery)

local CommunicationChannelsTypes = require(script.Parent.CommunicationChannelsTypes)

local function useRealtimePlatformChat(callback, p)
	RealtimeDelivery.useRealtimeNamespace("CommunicationChannels", function(p)
		if p.ChannelVertical == "PlatformChat" then
			callback(p)
		end
	end, p)
end

return useRealtimePlatformChat