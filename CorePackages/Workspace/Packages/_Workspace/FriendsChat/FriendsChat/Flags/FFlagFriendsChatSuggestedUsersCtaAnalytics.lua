local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

return game:DefineFastFlag("FriendsChatSuggestedUsersCtaAnalytics", false)
	and require(parent.SharedFlags).FFlagUserRowCtaAnalytics