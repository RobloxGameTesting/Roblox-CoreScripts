local Package = script.Parent.Parent
local networkRequestsTypes = require(Package.Types.networkRequestsTypes)

local ACCOUNT_SETTINGS_URL = require(Package.ACCOUNT_SETTINGS_URL)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.GET({ Name = "GetEmailSettings" }, function(callback)
		return callback(ACCOUNT_SETTINGS_URL):path("v1"):path("email")
	end)
end