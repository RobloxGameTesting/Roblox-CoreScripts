local FRIENDS_URL = require(script.Parent.Parent.FRIENDS_URL)
local networkingFriendsTypes = require(script.Parent.Parent.networkingFriendsTypes)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.GET({ Name = "GetFriendsFromUserId" }, function(callback, p, p2)
		return callback(FRIENDS_URL):path("v1"):path("users"):id(p):path("friends"):queryArgs({
			userSort = p2 and p2.userSort or nil,
		})
	end)
end