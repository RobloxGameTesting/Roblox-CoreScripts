local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local React = require(parent.React)
local MessageList = require(parent.ChatUIPrimitives.MessageList)

local function FriendsChatBubbleMessageListView(props)
	local element = React.createElement(MessageList, props.messageListProps)

	return React.createElement("Frame", {
		Name = "FriendsChatWindowSlot",
		LayoutOrder = props.layoutOrder,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 0),
		ZIndex = 1,
		[React.Change.AbsoluteSize] = props.onSlotAbsoluteSizeChanged,
		[React.Change.AbsolutePosition] = props.onSlotAbsolutePositionChanged,
		[React.Event.MouseEnter] = props.onHovered,
		[React.Event.MouseLeave] = props.onUnhovered,
	}, {
		flex = React.createElement("UIFlexItem", { FlexMode = Enum.UIFlexMode.Fill }),
		padding = React.createElement("UIPadding", {
			PaddingTop = props.topInset:map(function(offset: number)
				return UDim.new(0, offset)
			end),
		}),
		messageMask = React.createElement("CanvasGroup", {
			Name = "FriendsChatMessageMask",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			GroupTransparency = props.textTransparency,
			Visible = props.messagesVisible,
			Size = UDim2.fromScale(1, 1),
			[React.Change.AbsoluteSize] = props.onMaskAbsoluteSizeChanged,
			ref = props.maskRef,
		}, {
			fade = React.createElement("UIGradient", {
				Rotation = 90,
				Transparency = props.topFade,
			}),

			messageList = if props.isReady
				then React.createElement(React.Fragment, nil, { [props.conversationId] = element })
				else nil,
		}),
	})
end

return FriendsChatBubbleMessageListView