local Package = script.Parent.Parent
local networkRequestsTypes = require(Package.Types.networkRequestsTypes)

local ACCOUNT_INFORMATION_URL = require(Package.ACCOUNT_INFORMATION_URL)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.GET({ Name = "GetPhoneInformation" }, function(callback)
		return callback(ACCOUNT_INFORMATION_URL):path("v1"):path("phone")
	end)
end