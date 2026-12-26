local FriendsMenu = script:FindFirstAncestor("FriendsMenu")
local parent = FriendsMenu.Parent

local friendsMenuModalType = require(FriendsMenu.friendsMenuModalType)
local Constants = require(FriendsMenu.Constants)
local SharedFlags = require(parent.SharedFlags)
local GetFFlagFriendsMenuDummyLoadingFriendsFix = SharedFlags.GetFFlagFriendsMenuDummyLoadingFriendsFix

local function fn(p: number)
	return {
		displayName = "",
		friendFrequentRank = p,
		friendRank = p,
		hasVerifiedBadge = false,
		id = GetFFlagFriendsMenuDummyLoadingFriendsFix() and Constants.DummyFriendsPrefix .. tostring(p) or tostring(p),
		isFetching = true,
		isFriend = true,
		lastLocation = "",
		lastOnline = DateTime.now(),
		name = "",
		presence = "",
		isLoadingPlaceholder = true,
	}
end

local function generateDummyFriends(count: number)
	local result = {}
	for i = 1, count do
		result[i] = fn(i)
	end
	return result
end

return generateDummyFriends