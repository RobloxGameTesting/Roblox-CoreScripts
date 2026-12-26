local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local HttpService = game:GetService("HttpService")

local UrlBuilder = require(parent.UrlBuilder).UrlBuilder

return function(callback)
	local urlBuilder = UrlBuilder.fromString("auth:/v1/logoutfromallsessionsandreauthenticate")
	local postBody = HttpService:JSONEncode({
		SecureAuthenticationIntent = {
			clientPublicKey = "",
			clientEpochTimestamp = "",
			saiSignature = "",
			serverNonce = "",
		},
	})

	return callback(urlBuilder(), "POST", { postBody = postBody })
end