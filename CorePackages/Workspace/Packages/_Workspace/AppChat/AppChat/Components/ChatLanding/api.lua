local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)

local function ConversationListViewRecycler(props)
	local ConversationListViewRecycler2 = require(script.Parent.ConversationListViewRecycler)

	return React.createElement(ConversationListViewRecycler2, props)
end

return {
	ConversationListViewRecycler = ConversationListViewRecycler,
	ConversationRow = require(script.Parent.ConversationRow),
}