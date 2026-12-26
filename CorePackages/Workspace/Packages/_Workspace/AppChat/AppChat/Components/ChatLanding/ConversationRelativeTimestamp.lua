local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)

local function ConversationRelativeTimestamp(props)
	local hasUnreadMessages = props.hasUnreadMessages

	return React.createElement(
		Foundation.View,
		{ tag = "row auto-xy align-y-center gap-xsmall" },
		{
			timestamp = React.createElement(Foundation.Text, {
				tag = "auto-xy text-body-small content-default",
				LayoutOrder = 1,
				Text = props.timestampText,
			}),

			unreadDot = if hasUnreadMessages
				then React.createElement(Foundation.View, {
					tag = "size-200-200 radius-circle bg-action-emphasis",
					LayoutOrder = 2,
				})
				else nil,
		}
	)
end

return ConversationRelativeTimestamp