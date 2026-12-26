local FriendsNetworking = script:FindFirstAncestor("FriendsNetworking")
local parent = FriendsNetworking.Parent

local FRIENDS_URL = require(script.Parent.Parent.FRIENDS_URL)
local networkingFriendsTypes = require(script.Parent.Parent.networkingFriendsTypes)

local FFlagAddFriendsSessionId = require(parent.SharedFlags).FFlagAddFriendsSessionId

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.GET("GetFriendRequests", function(callback, data)
		return callback(FRIENDS_URL, { currentUserId = data.currentUserId }):path("v1")
			:path("my")
			:path("friends")
			:path("requests")
			:queryArgs({
				fetchMutualFriends = data.fetchMutualFriends,
				sortOrder = data.sortOrder,
				limit = data.limit,
				cursor = data.cursor,
				sessionId = if FFlagAddFriendsSessionId then data.sessionId else nil,
				uprankUnseen = true,
			})
	end)
end