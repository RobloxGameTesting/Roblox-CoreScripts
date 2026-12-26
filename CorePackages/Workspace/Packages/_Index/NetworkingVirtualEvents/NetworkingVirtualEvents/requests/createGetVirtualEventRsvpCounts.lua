local NetworkingVirtualEvents = script:FindFirstAncestor("NetworkingVirtualEvents")

local Http = require(NetworkingVirtualEvents.Parent.Http)

return function(p)
	local get = p.GET(script.Name, function(callback, p: string)
		return callback(Http.Url.APIS_URL)
			:path("virtual-events")
			:path("v1")
			:path("virtual-events")
			:id(p)
			:path("rsvps")
			:path("counters")
	end)

	return get
end