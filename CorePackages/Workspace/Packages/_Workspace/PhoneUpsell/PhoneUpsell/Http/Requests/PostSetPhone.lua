local HttpService = game:GetService("HttpService")
local PhoneUpsell = script:FindFirstAncestor("PhoneUpsell")
local parent = PhoneUpsell.Parent
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder

return function(callback, countryCode, prefix, phone, password)
	assert(type(countryCode) == "string", "invalid country code in set phone number")
	assert(type(prefix) == "string", "invalid prefix in set phone number")
	assert(type(phone) == "string", "invalid phone number in set phone number")

	assert(type(password) == "string" or password == nil, "invalid password in set phone number")
	local urlBuilder = UrlBuilder.fromString("accountinformation:phone")
	local postBody = HttpService:JSONEncode({
		password = password,
		countryCode = countryCode,
		prefix = prefix,
		phone = phone,
	})
	return callback(urlBuilder(), "POST", { postBody = postBody })
end