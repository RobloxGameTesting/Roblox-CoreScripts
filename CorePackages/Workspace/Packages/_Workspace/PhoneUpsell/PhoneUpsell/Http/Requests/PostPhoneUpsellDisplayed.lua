local PhoneUpsell = script:FindFirstAncestor("PhoneUpsell")
local parent = PhoneUpsell.Parent

local HttpService = game:GetService("HttpService")
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder

return function(callback, layerName: string, displayTime: number, userIgnored: boolean, flag: boolean)
	local postBody = HttpService:JSONEncode({
		layerName = layerName,
		displayTime = displayTime,
		userIgnored = userIgnored,
	})

	local urlBuilder = UrlBuilder.fromString("apis:upsellcard/v1/phone-verification/display-time")
	return callback(urlBuilder(), "POST", if flag then { postBody = postBody } else postBody)
end