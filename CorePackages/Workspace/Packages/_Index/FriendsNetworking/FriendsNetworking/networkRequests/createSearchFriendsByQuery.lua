local FRIENDS_URL = require(script.Parent.Parent.FRIENDS_URL)
local networkingFriendsTypes = require(script.Parent.Parent.networkingFriendsTypes)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.GET("SearchFriendsByQuery", function(callback, p, data)
		return callback(FRIENDS_URL)
			:path("v1")
			:path("users")
			:id(p)
			:path("friends")
			:path("search")
			:queryArgs({
				query = if data then data.query else nil,
				userSort = if data then data.userSort else nil,
				cursor = if data then data.cursor else nil,
				limit = if data then data.limit else nil,
			})
	end)
end