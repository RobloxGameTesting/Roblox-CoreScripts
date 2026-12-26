local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local React = require(parent.React)

local FriendsChatDependencyContext = require(script.Parent.FriendsChatDependencyContext)

local function useChatWindow()
	local friendsChatDependency = React.useContext(FriendsChatDependencyContext)
	if friendsChatDependency == nil then
		error("useChatWindow must be used within a FriendsChatDependencyBridge")
	end
	return friendsChatDependency.ChatWindow
end

return useChatWindow