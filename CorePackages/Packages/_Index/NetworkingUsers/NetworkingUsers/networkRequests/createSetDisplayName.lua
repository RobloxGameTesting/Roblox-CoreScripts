local USERS_URL = require(script.Parent.Parent.USERS_URL)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.PATCH({ Name = "SetDisplayName" }, function(callback, p, newDisplayName)
		return callback(USERS_URL):path("v1"):path("users"):id(p):path("display-names"):body({
			newDisplayName = newDisplayName,
		})
	end)
end