local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local HttpService = game:GetService("HttpService")

local UrlBuilder = require(parent.UrlBuilder).UrlBuilder

return function(callback, encrypted_users_data_blob)
	local urlBuilder = UrlBuilder.fromString("apis:account-switcher/v1/getLoggedInUsersMetadata")
	local postBody = HttpService:JSONEncode({
		encrypted_users_data_blob = encrypted_users_data_blob,
		remove_invalid_active_user = false,
	})

	return callback(urlBuilder(), "POST", { postBody = postBody })
end