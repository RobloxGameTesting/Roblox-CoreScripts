local FRIENDS_URL = require(script.Parent.Parent.FRIENDS_URL)
local networkingFriendsTypes = require(script.Parent.Parent.networkingFriendsTypes)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.GET(
		{ Name = "GetFriendshipStatus" },
		function(callback, p)
			return callback(FRIENDS_URL)
				:path("v1")
				:path("users")
				:id(p.currentUserId)
				:path("friends")
				:path("statuses")
				:expandedQueryArgsWithIds("userIds", { p.targetUserId })
		end
	)
end