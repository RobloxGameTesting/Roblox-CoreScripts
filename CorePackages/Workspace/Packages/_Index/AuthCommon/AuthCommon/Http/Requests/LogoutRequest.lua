local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local Http = require(parent.Http)
local Url = Http.Url
local FFlagEnableLogoutV3 = require(parent.SharedFlags).FFlagEnableLogoutV3

return function(callback)
	local text
	if FFlagEnableLogoutV3 then
		text = string.format("%sv3/logout", Url.AUTH_URL)
	else
		text = string.format("%sv1/logout", Url.AUTH_URL)
	end

	local postBody = FFlagEnableLogoutV3 and "{}" or ""
	return callback(text, "POST", { postBody = postBody, maxRetryCount = 0 })
end