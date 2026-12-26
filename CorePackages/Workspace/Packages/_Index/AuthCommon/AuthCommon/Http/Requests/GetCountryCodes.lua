local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent
local Url = require(parent.Http).Url
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder

local urlBuilder = UrlBuilder.new({
	base = Url.APIS_URL,
	path = "phone-number-api/v1/phone-prefix-list",
})
return function(callback)
	local result = urlBuilder()
	return callback(result, "GET")
end