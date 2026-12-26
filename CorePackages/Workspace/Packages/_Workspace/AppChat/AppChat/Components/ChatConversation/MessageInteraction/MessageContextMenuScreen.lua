local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local useNavigation = require(parent.Navigation).useNavigation

local MessageContextMenuContainer = require(script.Parent.MessageContextMenuContainer)

function MessageContextMenuScreen()
	local navigation = useNavigation()

	return React.createElement(MessageContextMenuContainer, {
		messageId = navigation.getParam("messageId"),
		conversationId = navigation.getParam("conversationId"),
		inputBoxRef = navigation.getParam("inputBoxRef"),
	})
end

return MessageContextMenuScreen