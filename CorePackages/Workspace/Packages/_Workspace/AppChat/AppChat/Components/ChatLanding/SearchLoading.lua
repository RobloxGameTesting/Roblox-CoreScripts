local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local useChatPagePadding = require(AppChat.Contexts.ChatPagePadding.useChatPagePadding)

local FFlagAppChatExtendConversationListRowDividers = require(AppChat.Flags.FFlagAppChatExtendConversationListRowDividers)
local FFlagAppChatRemoveConversationListDivider = require(AppChat.Flags.FFlagAppChatRemoveConversationListDivider)

local View = Foundation.View
local Skeleton = Foundation.Skeleton
local Radius = Foundation.Enums.Radius
local useTokens = Foundation.Hooks.useTokens

local udim = UDim2.fromOffset(94, 12)
local udim_2 = UDim2.fromOffset(169, 12)

local function SearchLoading(props)
	local chatPagePadding = useChatPagePadding()
	local tokens = useTokens()

	local children = {}
	for i = 1, 3 do
		children[`PlaceholderRow{i}`] = React.createElement(View, {
			tag = "row align-y-center gap-small",
			Size = UDim2.new(1, 0, 0, props.entryHeight),
			LayoutOrder = i,
			padding = {
				left = UDim.new(0, chatPagePadding.left),
				right =
					if FFlagAppChatExtendConversationListRowDividers then nil else UDim.new(0, chatPagePadding.right),
			},
		}, {
			Avatar = React.createElement(Skeleton, {
				Size = UDim2.fromOffset(tokens.Size.Size_1000, tokens.Size.Size_1000),
				radius = Radius.Circle,
				LayoutOrder = 1,
			}),
			Body = React.createElement(
				View,
				{ tag = "col fill size-0-full", LayoutOrder = 2 },
				{
					Lines = React.createElement(
						View,
						{
							tag = "col align-y-center fill gap-small size-full-0",
							LayoutOrder = 1,
							padding = if FFlagAppChatExtendConversationListRowDividers
								then { right = UDim.new(0, chatPagePadding.right) }
								else nil,
						},
						{
							Title = React.createElement(Skeleton, {
								Size = udim,
								LayoutOrder = 1,
							}),
							Subtitle = React.createElement(Skeleton, {
								Size = udim_2,
								LayoutOrder = 2,
							}),
						}
					),
					Divider = if i < 3 and not FFlagAppChatRemoveConversationListDivider
						then React.createElement(
							View,
							{ tag = "size-full-0 auto-y", LayoutOrder = 2 },
							{
								Line = React.createElement(Foundation.Divider),
							}
						)
						else nil,
				}
			),
		})
	end

	return React.createElement(View, {
		tag = "col size-full",
		padding = {
			top = UDim.new(0, props.topPadding or 0),
		},
	}, {
		ChatLoadingFrame = React.createElement(
			View,
			{ tag = "col size-full-0 auto-y" },
			children
		),
	})
end

return SearchLoading