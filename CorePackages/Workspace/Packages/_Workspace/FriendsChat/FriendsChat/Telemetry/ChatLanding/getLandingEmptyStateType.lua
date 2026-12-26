local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local EmptyStateType = require(parent.AppChat.EmptyStateType)

local function getLandingEmptyStateType(data, flag: boolean)
	if flag then
		return nil
	end
	if data.shouldShowBlockingError then
		return EmptyStateType.ConversationsLoadErrorView
	end
	if not data.shouldShowEmptyState then
		return nil
	end
	return if data.hasNoFriends then EmptyStateType.NoFriendsView else EmptyStateType.EmptyConversationList
end

return getLandingEmptyStateType