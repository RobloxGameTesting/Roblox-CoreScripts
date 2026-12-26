local USERS_URL = require(script.Parent.Parent.USERS_URL)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.GET({ Name = "GetDisplayNameValidation" }, function(callback, p, displayName)
		return callback(USERS_URL)
			:path("v1")
			:path("users")
			:id(p)
			:path("display-names")
			:path("validate")
			:queryArgs({ displayName = displayName })
	end)
end