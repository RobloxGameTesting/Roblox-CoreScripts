local RealtimeDelivery = script:FindFirstAncestor("RealtimeDelivery")
local parent = RealtimeDelivery.Parent
local List = require(parent.Cryo).List
local React = require(parent.React)
local RealtimeTypes = require(RealtimeDelivery.RealtimeTypes)

local useRobloxEventReceiver = require(script.Parent.useRobloxEventReceiver)
local useRealtimeNamespace = require(script.Parent.useRealtimeNamespace)

local function useRealtimeConnectionStateChanged(key: string, callback, p)
	local robloxEventReceiver = useRobloxEventReceiver()
	local ref = React.useRef(nil)

	useRealtimeNamespace(key, function(p)
		local sequenceNumber = p.SequenceNumber
		if sequenceNumber and (ref.current == nil or sequenceNumber > ref.current) then
			ref.current = sequenceNumber
		end
	end, List.join({ key }, p))

	React.useEffect(function()
		local result = robloxEventReceiver:observeEvent("signalR", function(signalR, _, currents)
			local current = currents[key]
			local flag = current ~= nil and (ref.current == nil or ref.current ~= current)

			if current then
				ref.current = current
			end

			callback(signalR, flag)
		end)

		return function()
			result:disconnect()
		end
	end, List.join({ robloxEventReceiver, ref.current }, p))
end

return useRealtimeConnectionStateChanged