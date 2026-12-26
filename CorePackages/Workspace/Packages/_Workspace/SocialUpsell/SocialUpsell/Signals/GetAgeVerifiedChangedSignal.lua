local NotificationService = game:GetService("NotificationService")

local SocialUpsell = script:FindFirstAncestor("SocialUpsell")
local parent = SocialUpsell.Parent

local AppCommonLib = require(parent.AppCommonLib)
local RealtimeDelivery = require(parent.RealtimeDelivery)

local FStringAEGIS2AppChatAgeVerifiedRealtimeNamespace = require(parent.SharedFlags).FStringAEGIS2AppChatAgeVerifiedRealtimeNamespace

local RobloxEventReceiver = RealtimeDelivery.RobloxEventReceiver

local robloxEventReceiver = RobloxEventReceiver.new(NotificationService)

local Signal = AppCommonLib.Signal

local signal

return function()
	if not signal then
		signal = Signal.new()

		if
			FStringAEGIS2AppChatAgeVerifiedRealtimeNamespace
			and #FStringAEGIS2AppChatAgeVerifiedRealtimeNamespace > 0
		then
			robloxEventReceiver:observeEvent(FStringAEGIS2AppChatAgeVerifiedRealtimeNamespace, function(p)
				if signal then
					signal:fire(p)
				end
			end)
		end
	end
	return signal
end