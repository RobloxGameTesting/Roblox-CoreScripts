local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local React = require(parent.React)

local useFriendsChatBubbleMessageListViewModel = require(script.Parent.useFriendsChatBubbleMessageListViewModel)
local FriendsChatBubbleMessageListView = require(script.Parent.FriendsChatBubbleMessageListView)

local function FriendsChatBubbleMessageListContainer(p)
	local friendsChatBubbleMessageListViewModel = useFriendsChatBubbleMessageListViewModel(p)
	return React.createElement(FriendsChatBubbleMessageListView, friendsChatBubbleMessageListViewModel)
end

return FriendsChatBubbleMessageListContainer