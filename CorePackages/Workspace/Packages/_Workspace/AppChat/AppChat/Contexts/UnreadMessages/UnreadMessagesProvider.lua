local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local UnreadMessagesDispatchContext = require(script.Parent.UnreadMessagesDispatchContext)

local function UnreadMessagesProvider(props)
	return React.createElement(UnreadMessagesDispatchContext.Provider, { value = props.dispatch }, props.children)
end

return UnreadMessagesProvider