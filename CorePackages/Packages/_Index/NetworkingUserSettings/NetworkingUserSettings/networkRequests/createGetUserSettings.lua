local Package = script.Parent.Parent
local API_URL = require(Package.API_URL)
local networkRequestsTypes = require(Package.Types.networkRequestsTypes)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.GET(script.Name, function(callback, p)
		return callback(API_URL)
			:path("user-settings-api")
			:path("v1")
			:path("user-settings")
			:queryArgs(p)
	end)
end