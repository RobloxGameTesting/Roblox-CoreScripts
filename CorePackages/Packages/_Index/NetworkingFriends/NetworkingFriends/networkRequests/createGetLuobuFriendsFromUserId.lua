local FRIENDS_URL = require(script.Parent.Parent.FRIENDS_URL)
local networkingFriendsTypes = require(script.Parent.Parent.networkingFriendsTypes)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.GET({ Name = "GetLuobuFriendsFromUserId" }, function(callback, p, data)
		return callback(FRIENDS_URL):path("v1"):path("users"):id(p):path("luobu-friends"):queryArgs({
			userOpenId = data.userOpenId,
			userAccessToken = data.userAccessToken,
			type = data.type,
			appType = data.appType,
		})
	end)
end