local Package = script.Parent.Parent

local API_URL = require(Package.API_URL)
local networkRequestsTypes = require(Package.Types.networkRequestsTypes)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.POST("UploadContactsByUser", function(callback, data)
		return callback(API_URL):path("contacts-api"):path("v1"):path("contacts"):body({
			countryCode = data.countryCode,
			contacts = data.contacts,
			source = data.source,
		})
	end)
end