local Package = script.Parent.Parent
local networkingPresenceTypes = require(Package.networkingPresenceTypes)
local PRESENCE_URL = require(Package.PRESENCE_URL)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.POST({ Name = "GetPresencesFromUserIds" }, function(callback, p)
		return callback(PRESENCE_URL)
			:path("v1")
			:path("presence")
			:path("users")
			:body({ userIds = p }):setStatusIds(p)
	end)
end