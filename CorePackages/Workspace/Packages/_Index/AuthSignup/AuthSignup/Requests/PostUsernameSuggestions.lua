local AuthSignup = script:FindFirstAncestor("AuthSignup")
local parent = AuthSignup.Parent

local HttpService = game:GetService("HttpService")
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder

return function(callback, username, birthday)
	assert(type(username) == "string", "invalid username")
	assert(type(birthday) == "string", "invalid birthday")

	local urlBuilder = UrlBuilder.fromString("auth:v1/validators/username")

	local postBody = HttpService:JSONEncode({
		username = username,
		birthday = birthday,
	})
	return callback(urlBuilder(), "POST", { postBody = postBody, maxRetryCount = 0 })
end