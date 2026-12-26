local VirtualEvents = script:FindFirstAncestor("VirtualEvents")

local HttpService = game:GetService("HttpService")

local parent = VirtualEvents.Parent
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder

return function(callback, id, rsvpStatus)
	local urlBuilder = UrlBuilder.fromString("apis:virtual-events/v1/virtual-events/{id}/rsvps")

	local postBody = HttpService:JSONEncode({ rsvpStatus = rsvpStatus })

	return callback(urlBuilder({ id = id }), "POST", { postBody = postBody }):andThen(function(p)
		return p.responseBody
	end)
end