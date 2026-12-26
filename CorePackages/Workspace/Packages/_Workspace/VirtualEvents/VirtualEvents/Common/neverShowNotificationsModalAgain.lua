local VirtualEvents = script:FindFirstAncestor("VirtualEvents")

local HttpService = game:GetService("HttpService")

local parent = VirtualEvents.Parent
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder

return function(callback)
	local urlBuilder = UrlBuilder.fromString("apis:virtual-events/v1/notifications/modal-history")

	return callback(urlBuilder(), "POST", { postBody = HttpService:JSONEncode({}) })
end