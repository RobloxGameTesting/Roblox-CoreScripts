local RealtimeDelivery = script:FindFirstAncestor("RealtimeDelivery")
local parent = RealtimeDelivery.Parent
local List = require(parent.Cryo).List
local React = require(parent.React)
local RealtimeTypes = require(RealtimeDelivery.RealtimeTypes)

local useRobloxEventReceiver = require(script.Parent.useRobloxEventReceiver)

local function useRealtimeNamespace(p: string, callback, p2)
	local robloxEventReceiver = useRobloxEventReceiver()

	React.useEffect(function()
		local result = robloxEventReceiver:observeEvent(p, callback)

		return function()
			result:disconnect()
		end
	end, List.join({ p, robloxEventReceiver }, p2))
end

return useRealtimeNamespace