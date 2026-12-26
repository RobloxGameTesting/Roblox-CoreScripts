local SocialCarousel = script:FindFirstAncestor("SocialCarousel")
local parent = SocialCarousel.Parent

local SharedFlags = require(parent.SharedFlags)
local Tile = require(SocialCarousel.Common.Enums).Tile

local FFlagShowRequestsInCarouselForAllUsers = SharedFlags.FFlagShowRequestsInCarouselForAllUsers

local function getFriendStatusFromTileType(p: string?)
	if FFlagShowRequestsInCarouselForAllUsers and p == Tile.FriendRequest then
		return Enum.FriendStatus.FriendRequestReceived
	elseif p == Tile.Friend then
		return Enum.FriendStatus.Friend
	end
	return Enum.FriendStatus.NotFriend
end

return getFriendStatusFromTileType