local FriendsCommon = script:FindFirstAncestor("FriendsCommon")
local parent = FriendsCommon.Parent

local FFlagFriendsStoresRealtimeListener = require(parent.SharedFlags).FFlagFriendsStoresRealtimeListener

local DataHydration = require(parent.DataHydration)
local friendsStore = DataHydration.Friends.FriendsStore.get()

local function handleFriendshipEvent(p)
	if p.friendshipUpdate.removedUserId then
		if not FFlagFriendsStoresRealtimeListener then
			friendsStore.UpdateIsFriendsWith(p.friendshipUpdate.removedUserId, false)
			friendsStore.UpdateFriendshipStatus(p.friendshipUpdate.removedUserId, Enum.FriendStatus.NotFriend)
		end
	elseif p.friendshipUpdate.addedUserId then
		friendsStore.RefetchOnlineFriends()
		if not FFlagFriendsStoresRealtimeListener then
			friendsStore.UpdateIsFriendsWith(p.friendshipUpdate.addedUserId, true)
			friendsStore.UpdateFriendshipStatus(p.friendshipUpdate.addedUserId, Enum.FriendStatus.Friend)
		end
	end
end

return handleFriendshipEvent