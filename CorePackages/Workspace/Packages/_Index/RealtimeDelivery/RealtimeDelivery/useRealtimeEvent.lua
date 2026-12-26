local RealtimeDelivery = script:FindFirstAncestor("RealtimeDelivery")
local RealtimeTypes = require(RealtimeDelivery.RealtimeTypes)

local useRealtimeNamespace = require(script.Parent.useRealtimeNamespace)

local function useRealtimeEvent(p: string, p2: string, callback, p3)
	useRealtimeNamespace(p, function(p)
		if p.Type == p2 then
			callback(p)
		end
	end, p3)
end

return useRealtimeEvent