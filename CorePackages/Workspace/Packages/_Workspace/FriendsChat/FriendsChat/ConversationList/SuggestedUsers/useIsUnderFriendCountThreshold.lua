local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local FriendsHydrationReact = require(parent.FriendsHydrationReact)

local getLocalUserId = require(FriendsChat.Utils.getLocalUserId)

local FIntFriendsChatSuggestedUsersFriendCountThreshold = require(FriendsChat.Flags.FIntFriendsChatSuggestedUsersFriendCountThreshold)

local useGetFriendsCountByUserId = FriendsHydrationReact.useGetFriendsCountByUserId

local function useIsUnderFriendCountThreshold(): boolean
	local localUserId = getLocalUserId()
	local getFriendsCountByUserId = useGetFriendsCountByUserId(if localUserId then tostring(localUserId) else nil)
	return getFriendsCountByUserId ~= nil
		and getFriendsCountByUserId < FIntFriendsChatSuggestedUsersFriendCountThreshold
end

return useIsUnderFriendCountThreshold