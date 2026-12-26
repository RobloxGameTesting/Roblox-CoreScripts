local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local HttpService = game:GetService("HttpService")
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local Promise = require(parent.Promise)

return function(callback, code, privateKey)
	if type(code) == "string" and type(privateKey) == "string" then
		local urlBuilder = UrlBuilder.fromString("apis:auth-token-service/v1/login/status")
		local postBody = HttpService:JSONEncode({
			code = code,
			privateKey = privateKey,
		})
		return callback(urlBuilder(), "POST", { postBody = postBody })
	elseif type(code) ~= "string" then
		return Promise.reject("invalid login code")
	end
	return Promise.reject("invalid private key")
end