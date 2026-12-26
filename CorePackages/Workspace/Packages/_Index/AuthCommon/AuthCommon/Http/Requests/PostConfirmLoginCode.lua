local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local HttpService = game:GetService("HttpService")
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder

return function(callback, code)
	assert(type(code) == "string", "invalid login code")
	local urlBuilder = UrlBuilder.fromString("apis:auth-token-service/v1/login/validateCode")
	local postBody = HttpService:JSONEncode({ code = code })
	return callback(urlBuilder(), "POST", { postBody = postBody })
end