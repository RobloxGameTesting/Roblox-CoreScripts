local byUserId = require(script.Parent.Friends.byUserId)
local countsByUserId = require(script.Parent.Friends.countsByUserId)
local requests = require(script.Parent.Friends.requests)
local recommendations = require(script.Parent.Friends.recommendations)
local friendshipStatus = require(script.Parent.Friends.friendshipStatus)
local friendsRankByUserId = require(script.Parent.Friends.friendsRankByUserId)
local contactNamesByUserId = require(script.Parent.Friends.contactNamesByUserId)

local v = {
	countsByUserId = {},
	byUserId = {},
	requests = { receivedCount = 0 },
	recommendations = {},
	friendshipStatus = {},
	friendsRankByUserId = {},
	contactNamesByUserId = {},
}

return function(p)
	return function(p2, p3)
		local v2 = p2 or v
		local fn = byUserId(p)
		local fn2 = countsByUserId(p)
		local fn3 = requests(p)
		local fn4 = recommendations(p)
		local fn5 = friendshipStatus(p)
		local fn6 = friendsRankByUserId(p)
		local fn7 = contactNamesByUserId(p)

		return {
			byUserId = fn(v2.byUserId, p3),

			countsByUserId = fn2(p2, p3),
			requests = fn3(v2.requests, p3),
			recommendations = fn4(v2.recommendations, p3),
			friendshipStatus = fn5(v2.friendshipStatus, p3),
			friendsRankByUserId = fn6(v2.friendsRankByUserId, p3),
			contactNamesByUserId = fn7(v2.contactNamesByUserId, p3),
		}
	end
end