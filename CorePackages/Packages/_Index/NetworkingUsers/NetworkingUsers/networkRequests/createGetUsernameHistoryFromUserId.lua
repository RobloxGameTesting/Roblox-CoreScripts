local USERS_URL = require(script.Parent.Parent.USERS_URL)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.GET({ Name = "GetUsernameHistoryFromUserId" }, function(callback, p)
		return callback(USERS_URL):path("v1"):path("users"):id(p):path("username-history")
	end)
end