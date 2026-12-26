local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local ViewRecycler = require(parent.ViewRecycler)

local function MessageListView(props)
	return React.createElement(ViewRecycler.VirtualList, props.listProps)
end

return React.memo(MessageListView)