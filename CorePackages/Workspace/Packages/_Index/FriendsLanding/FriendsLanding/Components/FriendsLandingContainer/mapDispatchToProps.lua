local FriendsLanding = script:FindFirstAncestor("FriendsLanding")
local dependencies = require(FriendsLanding.dependencies)

local FriendsNetworking = dependencies.FriendsNetworking

return function(callback)
	return {
		fetchFriends = function(p)
			return callback(FriendsNetworking.GetFriendsFromUserId.API(p))
		end,
		getFriendRequestsCount = function()
			return callback(FriendsNetworking.GetFriendRequestsCount.API())
		end,
		getInactiveFriends = function(p)
			return callback(FriendsNetworking.GetInactiveFriends.API(p))
		end,
	}
end