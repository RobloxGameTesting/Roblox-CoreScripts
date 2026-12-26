local Package = script.Parent.Parent
local API_URL = require(Package.API_URL)
local networkRequestsTypes = require(Package.Types.networkRequestsTypes)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.POST(
		{ Name = "GetContactEntitiesByContactId" },
		function(callback, userContactIds)
			return callback(API_URL):path("contacts-api"):path("v1"):path("contacts"):path("entities"):body({
				userContactIds = userContactIds,
			})
		end
	)
end