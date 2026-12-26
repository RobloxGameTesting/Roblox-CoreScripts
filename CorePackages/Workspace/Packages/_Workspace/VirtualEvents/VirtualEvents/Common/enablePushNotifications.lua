local VirtualEvents = script:FindFirstAncestor("VirtualEvents")

local HttpService = game:GetService("HttpService")

local parent = VirtualEvents.Parent
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder

return function(callback)
	local urlBuilder = UrlBuilder.fromString("apis:virtual-events/v1/notifications/preferences")

	local postBody = HttpService:JSONEncode({ isEnabled = true })

	return callback(urlBuilder(), "POST", { postBody = postBody })
end