local HttpService = game:GetService("HttpService")
local PhoneUpsell = script:FindFirstAncestor("PhoneUpsell")
local parent = PhoneUpsell.Parent
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder

return function(callback, code)
	assert(type(code) == "string", "invalid code in verify phone code")

	assert(not string.match(code, "%D"), "invalid code in verify phone code")
	local urlBuilder = UrlBuilder.fromString("accountinformation:phone/verify")
	local postBody = HttpService:JSONEncode({ code = code })
	return callback(urlBuilder(), "POST", { postBody = postBody })
end