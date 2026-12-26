local FRIENDS_URL = require(script.Parent.Parent.FRIENDS_URL)
local networkingFriendsTypes = require(script.Parent.Parent.networkingFriendsTypes)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.POST("SendTCRequest", function(callback, p)
		return callback(FRIENDS_URL):path("v1"):path("users"):id(p):path("send-trusted-friend-request"):body({})
	end)
end