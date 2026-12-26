local VirtualEvents = script:FindFirstAncestor("VirtualEvents")
local parent = VirtualEvents.Parent
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder

return function(callback, id)
	local urlBuilder = UrlBuilder.fromString("apis:virtual-events/v1/virtual-events/{id}")

	return callback(urlBuilder({ id = id }), "GET"):andThen(function(p)
		return p.responseBody and p.responseBody.thumbnails or {}
	end, function()
		return {}
	end)
end