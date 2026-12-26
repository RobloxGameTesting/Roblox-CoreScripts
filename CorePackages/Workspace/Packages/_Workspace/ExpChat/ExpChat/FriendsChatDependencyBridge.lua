local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local React = require(parent.React)

local ChatWindow = require(ExpChat.ChatWindow.UI.ChatWindow)
local FriendsChatDependencyContext = require(parent.FriendsChat.FriendsChatDependencyContext)

local value = { ChatWindow = ChatWindow }

local function FriendsChatDependencyBridge(props)
	return React.createElement(FriendsChatDependencyContext.Provider, { value = value }, props.children)
end

return FriendsChatDependencyBridge