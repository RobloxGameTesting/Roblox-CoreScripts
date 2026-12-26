local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Foundation = require(parent.Foundation)
local ConversationTitleWithFacePile = require(AppChat.Components.ChatConversation.ConversationTitleWithFacePile)
local FFlagAppChatFoundationHeaderBar = require(AppChat.Flags.FFlagAppChatFoundationHeaderBar)
local useTokens = Foundation.Hooks.useTokens

local React = require(parent.React)

local function HeaderBarTitleLeftAligned(props)
	local tokens = useTokens()
	return React.createElement(Foundation.View, {
		Size = UDim2.new(1, 0, 1, 0),
		layout = {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, tokens.Gap.Medium),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center,
		},
	}, {
		LeftFrame = if props.renderLeft
			then React.createElement(Foundation.View, {
				AutomaticSize = Enum.AutomaticSize.XY,
				LayoutOrder = 1,
				ItemLineAlignment = Enum.ItemLineAlignment.Center,
			}, React.createElement(props.renderLeft))
			else nil,

		CenterFrame = React.createElement(Foundation.View, {
			flexItem = { FlexMode = Enum.UIFlexMode.Fill },

			Size = if FFlagAppChatFoundationHeaderBar
				then UDim2.new(1, 0, 0, tokens.Size.Size_1000)
				else UDim2.new(1, 0, 1, 0),
			LayoutOrder = 2,
		}, {
			ConversationTitle = React.createElement(ConversationTitleWithFacePile, {
				titleText = props.titleText,
				conversationId = props.conversationId,
				navigateToChatDetails = props.navigateToChatDetails,
			}),
		}),
		RightFrame = if props.renderRight
			then React.createElement(Foundation.View, {
				tag = if props.ignoreRightMargin then nil else "padding-right-small",
				AutomaticSize = Enum.AutomaticSize.XY,
				ItemLineAlignment = Enum.ItemLineAlignment.Center,
				LayoutOrder = 3,
			}, React.createElement(props.renderRight))
			else nil,
	})
end

return HeaderBarTitleLeftAligned