local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local UrlBuilder = require(parent.UrlBuilder).UrlBuilder

return function(callback)
	local urlBuilder = UrlBuilder.fromString("auth:v1/session/refresh")
	return callback(urlBuilder(), "POST", { postBody = "" })
end