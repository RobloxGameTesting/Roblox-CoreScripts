local FriendsLanding = script:FindFirstAncestor("FriendsLanding")
local dependencies = require(FriendsLanding.dependencies)

local RoduxFriends = dependencies.RoduxFriends
local convertActions = require(script.Parent.convertActions)
local friendsActionAdaptor = require(script.Parent.friendsActionAdaptor)

local options = {
	countsByUserId = {},
	byUserId = {},
	requests = { receivedCount = 0 },
}

return function(p)
	return convertActions(
		RoduxFriends.installReducer(),
		friendsActionAdaptor(p),
		options
	)
end