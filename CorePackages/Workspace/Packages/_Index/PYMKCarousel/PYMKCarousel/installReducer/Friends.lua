local PYMKCarousel = script:FindFirstAncestor("PYMKCarousel")
local dependencies = require(PYMKCarousel.dependencies)

local RoduxFriends = dependencies.RoduxFriends
local convertActions = dependencies.convertActions
local friendsActionAdaptor = dependencies.friendsActionAdaptor
local llama = dependencies.llama
local friendsOmniActionAdaptor = require(script.Parent.friendsOmniActionAdaptor)
local options = {
	countsByUserId = {},
	byUserId = {},
	requests = {
		receivedCount = 0,
		newFriendRequestsCount = 0,
		byUserId = {},
		mutualFriends = {},
		sentAt = {},
		sourceUniverseIds = {},
	},
	recommendations = {
		byUserId = {},
		bySource = {},
	},
	friendshipStatus = {},
	friendsRankByUserId = {},
}

local result = RoduxFriends.installReducer()

local function fn(p) -- 1 equivalent call inferred from this helper
	return llama.Dictionary.join(friendsActionAdaptor(RoduxFriends), friendsOmniActionAdaptor(p))
end

return function(p)
	return convertActions(result, fn(p), options) -- inferred equivalent call
end