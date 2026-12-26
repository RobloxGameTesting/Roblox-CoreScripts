local FriendRequests = script:FindFirstAncestor("FriendRequests")
local parent = FriendRequests.Parent

local FriendsRequests = require(parent.DataHydration.FriendsRequests)

local FFlagAddFriendsPageKeepAcceptedRequest = require(parent.SharedFlags).FFlagAddFriendsPageKeepAcceptedRequest

local function removeAcceptedFriendRequest(p: string)
	if FFlagAddFriendsPageKeepAcceptedRequest then
		return
	end
	FriendsRequests.FriendsRequestsStore.get().removeFriendRequestByUserId(p)
end

return removeAcceptedFriendRequest