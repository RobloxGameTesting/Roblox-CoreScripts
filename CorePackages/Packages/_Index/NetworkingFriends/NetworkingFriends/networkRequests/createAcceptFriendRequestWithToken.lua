local FRIENDS_URL = require(script.Parent.Parent.FRIENDS_URL)
local networkingFriendsTypes = require(script.Parent.Parent.networkingFriendsTypes)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.POST({ Name = "AcceptFriendRequestWithToken" }, function(callback, data)
		return callback(FRIENDS_URL, {
			currentUserId = data.currentUserId,
		}):path("v1"):path("users"):id(data.targetUserId):path("accept-friend-request-with-token"):body({
			friendingToken = data.friendingToken,
		})
	end)
end