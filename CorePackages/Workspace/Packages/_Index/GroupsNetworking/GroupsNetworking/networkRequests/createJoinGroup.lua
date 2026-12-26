local GroupsNetworking = script:FindFirstAncestor("GroupsNetworking")

local GROUPS_URL = require(GroupsNetworking.GROUPS_URL)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.POST("JoinGroup", function(callback, p)
		return callback(GROUPS_URL):path("v1"):path("groups"):id(p.groupId):path("users"):body({})
	end)
end