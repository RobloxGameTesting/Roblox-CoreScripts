local AuthCommon = script:FindFirstAncestor("AuthCommon")
local HttpService = game:GetService("HttpService")
local parent = AuthCommon.Parent
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local UsernameValidationContext = require(AuthCommon.Enums.UsernameValidationContext)

return function(callback, username, birthday, context)
	if not context then
		context = UsernameValidationContext.Unknown
	end

	assert(type(username) == "string", "invalid username")
	assert(type(birthday) == "string", "invalid birthday")

	local urlBuilder = UrlBuilder.fromString("auth:v2/usernames/validate")

	local postBody = HttpService:JSONEncode({
		username = username,
		birthday = birthday,
		context = context,
	})

	return callback(urlBuilder(), "POST", { postBody = postBody })
end