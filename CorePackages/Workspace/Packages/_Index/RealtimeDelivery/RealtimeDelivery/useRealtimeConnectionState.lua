local RealtimeDelivery = script:FindFirstAncestor("RealtimeDelivery")
local parent = RealtimeDelivery.Parent
local React = require(parent.React)

local useRobloxEventReceiver = require(script.Parent.useRobloxEventReceiver)

local function useRealtimeConnectionState()
	local robloxEventReceiver = useRobloxEventReceiver()
	local state, setState = React.useState(Enum.ConnectionState.Connected)

	React.useEffect(function()
		local result = robloxEventReceiver:observeEvent("signalR", function(signalR)
			setState(signalR)
		end)

		return function()
			result:disconnect()
		end
	end, { robloxEventReceiver })

	return state
end

return useRealtimeConnectionState