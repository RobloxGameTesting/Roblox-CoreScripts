local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local UserList = require(parent.UserList)
local useChatWindowWidth = require(parent.ExpChatIntegration.useChatWindowWidth)

local FIntFriendsChatSuggestedUsersXSmallRowChatWidth = require(FriendsChat.Flags.FIntFriendsChatSuggestedUsersXSmallRowChatWidth)

local RowSize = UserList.Enums.RowSize

local function useSuggestedUserRowSize()
	local chatWindowWidth = useChatWindowWidth()
	if chatWindowWidth ~= nil and chatWindowWidth < FIntFriendsChatSuggestedUsersXSmallRowChatWidth then
		return RowSize.XSmall
	end
	return RowSize.Small
end

return useSuggestedUserRowSize