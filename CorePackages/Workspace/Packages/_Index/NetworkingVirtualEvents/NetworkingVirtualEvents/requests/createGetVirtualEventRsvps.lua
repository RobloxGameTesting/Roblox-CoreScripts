local NetworkingVirtualEvents = script:FindFirstAncestor("NetworkingVirtualEvents")

local Http = require(NetworkingVirtualEvents.Parent.Http)

return function(p)
	local get = p.GET(script.Name, function(callback, p: string, p2)
		local result = callback(Http.Url.APIS_URL)
			:path("virtual-events")
			:path("v1")
			:path("virtual-events")
			:id(p)
		local path = result:path("rsvps")

		if p2 then
			path = path:queryArgs(p2)
		end

		return path
	end)

	return get
end