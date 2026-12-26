local AVATAR_URL = require(script.Parent.Parent.AVATAR_URL)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.GET({ Name = "GetCurrentlyWearing" }, function(callback, p)
		return callback(AVATAR_URL):path("v1"):path("users"):id(p):path("currently-wearing")
	end)
end