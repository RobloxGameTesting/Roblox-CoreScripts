local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent
local HttpService = game:GetService("HttpService")
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder

return function(callback, username, password)
	assert(type(username) == "string", "invalid username")
	assert(type(password) == "string", "invalid password")

	local urlBuilder = UrlBuilder.fromString("auth:v2/passwords/validate")

	local postBody = HttpService:JSONEncode({
		username = username,
		password = password,
	})

	return callback(urlBuilder(), "POST", { postBody = postBody })
end