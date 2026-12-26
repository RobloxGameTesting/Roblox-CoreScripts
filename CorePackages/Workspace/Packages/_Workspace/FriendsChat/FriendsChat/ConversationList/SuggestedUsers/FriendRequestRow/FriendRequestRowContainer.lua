local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local FriendRequests = require(parent.FriendRequests)
local React = require(parent.React)

local useFriendRequestRowViewModel = require(script.Parent.useFriendRequestRowViewModel)

local function FriendRequestRowContainer(p)
	local friendRequestRowViewModel = useFriendRequestRowViewModel(p)
	return React.createElement(FriendRequests.FriendRequestRow, friendRequestRowViewModel)
end

return FriendRequestRowContainer