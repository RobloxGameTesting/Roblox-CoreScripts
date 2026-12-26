local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local UrlBuilder = require(parent.UrlBuilder).UrlBuilder

return function(callback)
	local urlBuilder = UrlBuilder.fromString("apis:auth-token-service/v1/login/create")
	return callback(urlBuilder(), "POST", { postBody = "" })
end