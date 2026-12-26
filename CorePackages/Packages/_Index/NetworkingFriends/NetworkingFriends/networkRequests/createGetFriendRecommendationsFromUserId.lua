local FRIENDS_URL = require(script.Parent.Parent.FRIENDS_URL)
local networkingFriendsTypes = require(script.Parent.Parent.networkingFriendsTypes)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.GET({ Name = "GetFriendRecommendationsFromUserId" }, function(callback, p)
		return callback(FRIENDS_URL)
			:path("v1")
			:path("users")
			:id(p.targetUserId)
			:path("friends")
			:path("recommendations")
			:queryArgs({
				source = p.source,
			})
	end)
end