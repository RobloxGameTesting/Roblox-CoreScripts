local FRIENDS_URL = require(script.Parent.Parent.FRIENDS_URL)
local networkingFriendsTypes = require(script.Parent.Parent.networkingFriendsTypes)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.GET(
		{ Name = "GetExtendedFriendshipStatus" },
		function(callback, p)
			return callback(FRIENDS_URL)
				:path("v1")
				:path("my")
				:path("friends")
				:id(p.targetUserId)
				:path("status")
		end
	)
end