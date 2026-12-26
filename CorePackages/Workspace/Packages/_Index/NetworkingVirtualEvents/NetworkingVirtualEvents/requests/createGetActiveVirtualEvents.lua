local NetworkingVirtualEvents = script:FindFirstAncestor("NetworkingVirtualEvents")

local Http = require(NetworkingVirtualEvents.Parent.Http)

return function(p)
	local get = p.GET(script.Name, function(callback, p)
		local path = callback(Http.Url.APIS_URL):path("virtual-events"):path("v1"):path("virtual-events"):path("active")

		if p then
			path = path:queryArgs(p)
		end

		return path
	end)

	return get
end