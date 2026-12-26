local FRIENDS_URL = require(script.Parent.Parent.FRIENDS_URL)
local networkingFriendsTypes = require(script.Parent.Parent.networkingFriendsTypes)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.POST(
		{ Name = "RequestFriendshipFromContactId" },
		function(callback, p)
			return callback(FRIENDS_URL, { currentUserId = p.currentUserId }):path("v1")
				:path("contacts")
				:id(p.contactId)
				:path("request-friendship")
				:body({})
		end
	)
end