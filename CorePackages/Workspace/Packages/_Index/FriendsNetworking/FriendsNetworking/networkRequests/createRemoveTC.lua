local FRIENDS_URL = require(script.Parent.Parent.FRIENDS_URL)
local networkingFriendsTypes = require(script.Parent.Parent.networkingFriendsTypes)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.POST("RemoveTC", function(callback, p)
		return callback(FRIENDS_URL)
			:path("v1")
			:path("users")
			:id(p)
			:path("remove-trusted-friend")
			:body({})
	end)
end