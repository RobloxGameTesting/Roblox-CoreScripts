local FRIENDS_URL = require(script.Parent.Parent.FRIENDS_URL)
local networkingFriendsTypes = require(script.Parent.Parent.networkingFriendsTypes)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.POST({ Name = "DeclineAllFriendRequests" }, function(callback, p)
		return callback(FRIENDS_URL, {
			currentUserId = p.currentUserId,
		}):path("v1"):path("user"):path("friend-requests"):path("decline-all"):body({})
	end)
end