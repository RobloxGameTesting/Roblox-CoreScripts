local FriendsLanding = script:FindFirstAncestor("FriendsLanding")
local dependencies = require(FriendsLanding.dependencies)
local SocialLibraries = dependencies.SocialLibraries
local getDeepValue = SocialLibraries.Dictionary.getDeepValue

local FriendsNetworking = dependencies.FriendsNetworking

return function(p)
	local deepValue = getDeepValue(p, string.format("FriendsLanding.Friends.byUserId.%s", p.LocalUserId))

	return {
		localUserId = p.LocalUserId,
		screenSize = p.ScreenSize,
		inactiveFriendsNetworkRequestStatus = FriendsNetworking.GetInactiveFriends.getStatus(p, p.LocalUserId),
		friendRequestCount = getDeepValue(p, "FriendsLanding.Friends.requests.receivedCount") or 0,
		totalFriendCount = deepValue and #deepValue or 0,
	}
end