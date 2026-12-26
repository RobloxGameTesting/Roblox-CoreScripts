local Package = script.Parent.Parent

local React = require(Package.React)
local Foundation = require(Package.Foundation)
local MessageList = require(Package.ChatUIPrimitives.MessageList)
local useMessageListViewModel = require(script.Parent.useMessageListViewModel)

local function MessageListContainer(props)
	local messageListViewModel = useMessageListViewModel(props)
	return React.createElement(Foundation.View, {
		tag = "size-full",
		padding = props.contentPadding,
		testId = "--social-exp-chat-message-list",
	}, {
		MessageList = React.createElement(MessageList, messageListViewModel),
	})
end

return React.memo(MessageListContainer)