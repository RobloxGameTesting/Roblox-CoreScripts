local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)

local MessageListV2View = require(script.Parent.MessageListV2View)
local useMessageListV2ViewModel = require(script.Parent.useMessageListV2ViewModel)

local function ConversationMessageList(p)
	local messageListV2ViewModel = useMessageListV2ViewModel(p)
	return React.createElement(MessageListV2View, messageListV2ViewModel)
end

local function MessageListV2Container(props)
	local clone = table.clone(props)
	clone.key = props.conversationId
	return React.createElement(ConversationMessageList, clone)
end

return React.memo(MessageListV2Container)