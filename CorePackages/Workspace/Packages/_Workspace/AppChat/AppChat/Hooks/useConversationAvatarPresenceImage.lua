local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local useGetPresenceByUserId = require(parent.FriendsCommon).Hooks.useGetPresenceByUserId
local userPresenceUtils = require(AppChat.Users.userPresenceUtils)

local function useConversationAvatarPresenceImage(p: string?)
	local getPresenceByUserId = useGetPresenceByUserId(p)
	return userPresenceUtils.getUserDisplayPresence(getPresenceByUserId).image
end

return useConversationAvatarPresenceImage