local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local ViewRecycler = require(parent.ViewRecycler)

local ConversationMessageSkeletonList = require(AppChat.Components.ChatConversation.ConversationMessageSkeletonList)
local MessageListContext = require(script.Parent.MessageListContext)

local function renderLoading(showLoadingSkeleton: boolean) -- 2 equivalent calls inferred from this helper
	if showLoadingSkeleton then
		return React.createElement(ConversationMessageSkeletonList, { size = UDim2.fromScale(1, 1) })
	end
	return nil
end

local function MessageListV2View(props)
	return React.createElement(MessageListContext.Provider, { value = props.contextValue }, {
		Content = if props.isLoading
			then renderLoading(props.showLoadingSkeleton) -- inferred equivalent call
			else React.createElement(Foundation.View, { Size = UDim2.fromScale(1, 1) }, {
				List = React.createElement(ViewRecycler.VirtualList, props.listProps),
				Loading = if props.isListVisible then nil else renderLoading(props.showLoadingSkeleton), -- inferred equivalent call
			}),
	})
end

return React.memo(MessageListV2View)