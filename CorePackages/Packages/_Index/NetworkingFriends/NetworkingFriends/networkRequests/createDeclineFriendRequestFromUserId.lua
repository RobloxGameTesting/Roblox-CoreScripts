local FRIENDS_URL = require(script.Parent.Parent.FRIENDS_URL)
local networkingFriendsTypes = require(script.Parent.Parent.networkingFriendsTypes)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.POST({ Name = "DeclineFriendRequesterUserId" }, function(callback, p)
		return callback(FRIENDS_URL, {
			currentUserId = p.currentUserId,
		}):path("v1"):path("users"):id(p.targetUserId):path("decline-friend-request"):body({})
	end)
end