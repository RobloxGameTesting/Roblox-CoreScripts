local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local Url = require(parent.Http).Url
local Http = require(parent.Http)
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder

return function(callback, p: string)
	local urlBuilder = UrlBuilder.new({
		base = Url.USERS_URL,
		path = `users/{p}`,
	})
	local result = urlBuilder()
	return callback(result, "GET")
end