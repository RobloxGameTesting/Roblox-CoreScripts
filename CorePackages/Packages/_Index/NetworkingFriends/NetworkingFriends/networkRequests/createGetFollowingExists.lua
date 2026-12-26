local FRIENDS_URL = require(script.Parent.Parent.FRIENDS_URL)
local networkingFriendsTypes = require(script.Parent.Parent.networkingFriendsTypes)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.POST({ Name = "GetFollowingExists" }, function(callback, p)
		return callback(FRIENDS_URL):path("v1"):path("user"):path("following-exists")
			:body({ targetUserIds = p.targetUserIds })
	end)
end