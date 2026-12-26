local SocialUpsell = script:FindFirstAncestor("SocialUpsell")
local parent = SocialUpsell.Parent

local React = require(parent.React)
local RealtimeDelivery = require(parent.RealtimeDelivery)
local GetAgeVerifiedChangedSignal = require(SocialUpsell.Signals.GetAgeVerifiedChangedSignal)

local FStringAEGIS2AppChatAgeVerifiedRealtimeNamespace = require(parent.SharedFlags).FStringAEGIS2AppChatAgeVerifiedRealtimeNamespace

function SocialUpsellEventReceiver(p)
	RealtimeDelivery.useRealtimeConnectionStateChanged(
		FStringAEGIS2AppChatAgeVerifiedRealtimeNamespace,
		function(connectionState, flag)
			if connectionState == Enum.ConnectionState.Connected and flag then
				GetAgeVerifiedChangedSignal():fire()
			end
		end,
		{}
	)

	React.useEffect(function()
		if p.shouldRequestAppAgeSignals then
			local appAgeSignalsManager = require(parent.AppStoreAgeSignalsManager).AppAgeSignalsManager
			appAgeSignalsManager.requestAppAgeSignals():catch(function() end)
		end
	end, { p.shouldRequestAppAgeSignals })

	React.useEffect(function()
		local connection
		if p.onAgeVerifiedChange then
			connection = GetAgeVerifiedChangedSignal():connect(p.onAgeVerifiedChange)
		end
		return function()
			if connection then
				connection:disconnect()
			end
		end
	end, { p.onAgeVerifiedChange })

	return nil
end

return SocialUpsellEventReceiver