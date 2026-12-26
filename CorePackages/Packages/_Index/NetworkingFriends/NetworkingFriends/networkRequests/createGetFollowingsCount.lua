local FRIENDS_URL = require(script.Parent.Parent.FRIENDS_URL)
local networkingFriendsTypes = require(script.Parent.Parent.networkingFriendsTypes)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.GET(
		{ Name = "GetFollowingsCount" },
		function(callback, p)
			return callback(FRIENDS_URL)
				:path("v1")
				:path("users")
				:id(p)
				:path("followings")
				:path("count")
		end
	)
end