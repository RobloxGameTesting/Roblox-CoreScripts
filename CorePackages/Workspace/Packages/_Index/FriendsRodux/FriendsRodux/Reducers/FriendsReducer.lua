local byUserId = require(script.Parent.Friends.byUserId)
local countsByUserId = require(script.Parent.Friends.countsByUserId)
local requests = require(script.Parent.Friends.requests)
local recommendations = require(script.Parent.Friends.recommendations)
local followings = require(script.Parent.Friends.followings)
local friendshipStatus = require(script.Parent.Friends.friendshipStatus)
local friendsRankByUserId = require(script.Parent.Friends.friendsRankByUserId)
local contactNamesByUserId = require(script.Parent.Friends.contactNamesByUserId)

local v = {
	countsByUserId = {},
	byUserId = {},
	requests = {
		receivedCount = 0,
		newFriendRequestsCount = 0,
	},
	recommendations = {},
	followings = {},
	friendshipStatus = {},
	friendsRankByUserId = {},
	contactNamesByUserId = {},
}

return function(p)
	local fn = byUserId(p)
	local fn2 = countsByUserId(p)
	local fn3 = requests(p)
	local fn4 = recommendations(p)
	local fn5 = followings(p)
	local fn6 = friendshipStatus(p)
	local fn7 = friendsRankByUserId(p)
	local fn8 = contactNamesByUserId(p)

	return function(p, p2)
		local v2 = p or v
		return {
			byUserId = fn(v2.byUserId, p2),

			countsByUserId = fn2(v2.countsByUserId, p2),
			requests = fn3(v2.requests, p2),
			recommendations = fn4(v2.recommendations, p2),
			followings = fn5(v2.followings, p2),
			friendshipStatus = fn6(v2.friendshipStatus, p2),
			friendsRankByUserId = fn7(v2.friendsRankByUserId, p2),
			contactNamesByUserId = fn8(v2.contactNamesByUserId, p2),
		}
	end
end