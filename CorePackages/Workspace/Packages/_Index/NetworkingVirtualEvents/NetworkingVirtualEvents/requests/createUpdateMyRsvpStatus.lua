local NetworkingVirtualEvents = script:FindFirstAncestor("NetworkingVirtualEvents")

local Http = require(NetworkingVirtualEvents.Parent.Http)
local types = require(NetworkingVirtualEvents.types)

return function(p)
	local post = p.POST(script.Name, function(callback, p: string, rsvpStatus)
		local body = callback(Http.Url.APIS_URL)
			:path("virtual-events")
			:path("v1")
			:path("virtual-events")
			:id(p)
			:path("rsvps")
			:body({ rsvpStatus = rsvpStatus })

		return body
	end)

	return post
end