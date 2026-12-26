local UserSearch = script:FindFirstAncestor("UserSearch")
local parent = UserSearch.Parent

local RoduxFriends = require(UserSearch.Rodux.RoduxFriends)
local convertActions = require(parent.SocialReducerAdaptors).convertActions
local friendsActionAdaptor = require(parent.SocialReducerAdaptors).friendsActionAdaptor

local options = {
	countsByUserId = {},
	byUserId = {},
	requests = { receivedCount = 0 },
	recommendations = {},
	friendshipStatus = {},
	followings = {},
	friendsRankByUserId = {},
}

local result = RoduxFriends.installReducer()

return convertActions(result, friendsActionAdaptor(RoduxFriends), options)