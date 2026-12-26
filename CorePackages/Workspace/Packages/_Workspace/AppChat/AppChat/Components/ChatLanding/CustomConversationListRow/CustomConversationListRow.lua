local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)

local FFlagDebugAppChatEnableDomLocators = require(AppChat.Flags.FFlagDebugAppChatEnableDomLocators)

local FFlagAppChatExtendConversationListRowDividers = require(AppChat.Flags.FFlagAppChatExtendConversationListRowDividers)
local FFlagAppChatRemoveConversationListDivider = require(AppChat.Flags.FFlagAppChatRemoveConversationListDivider)

local FFlagAppChatAlignCustomConversationListRowChevron = require(AppChat.Flags.FFlagAppChatAlignCustomConversationListRowChevron)

local useCustomConversationListRowPresentation = require(script.Parent.useCustomConversationListRowPresentation)

local function CustomConversationListRow(props)
	local customConversationListRowPresentation = useCustomConversationListRowPresentation({
		entryHeight = props.entryHeight,
		onActivated = props.onActivated,
	})
	local tokens = Foundation.Hooks.useTokens()
	local showBackground = customConversationListRowPresentation.showBackground
	local udim = UDim.new(0, customConversationListRowPresentation.pagePaddingLeft)
	local udim_2 = UDim.new(0, customConversationListRowPresentation.pagePaddingRight)

	return React.createElement(Foundation.View, {
		backgroundStyle = tokens.Color.None,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, customConversationListRowPresentation.entryHeight),
		testId = if FFlagDebugAppChatEnableDomLocators then props.testId else nil,
	}, {
		customCell = React.createElement(
			Foundation.View,
			{
				Name = "customCell",

				Size = if FFlagAppChatExtendConversationListRowDividers then nil else UDim2.fromScale(1, 1),
				tag = {
					["size-full"] = true,
					["bg-surface-0"] = showBackground,
				},
				backgroundStyle = if showBackground then nil else tokens.Color.None,
				selection = { Selectable = true },
				onActivated = customConversationListRowPresentation.onActivated,
				stateLayer =
					if showBackground then {
						affordance = Foundation.Enums.StateLayerAffordance.Background,
					} else nil,
			},
			{
				content = React.createElement(Foundation.View, {
					Size = if FFlagAppChatExtendConversationListRowDividers then nil else UDim2.fromScale(1, 1),
					tag = "row align-y-center gap-small size-full",
					padding = {
						left = udim,
						right = if FFlagAppChatExtendConversationListRowDividers then nil else udim_2,
					},
				}, {
					icon = React.createElement(
						Foundation.View,
						{ tag = "row align-x-center align-y-center size-1000-1000", LayoutOrder = 0 },
						{
							iconTile = React.createElement(
								Foundation.View,
								{ tag = "row align-x-center align-y-center size-900-900 radius-medium bg-surface-100" },
								{
									icon = React.createElement(Foundation.Icon, {
										name = props.entryIcon,
										size = Foundation.Enums.IconSize.Medium,
										style = tokens.Color.Content.Emphasis,
									}),
								}
							),
						}
					),

					body = React.createElement(
						Foundation.View,
						{ tag = "col fill size-0-full clip", Name = "body", LayoutOrder = 1 },
						{
							mainContent = React.createElement(
								Foundation.View,
								{
									tag = "row align-y-center fill gap-small size-full-0 clip",
									Name = "mainContent",
									LayoutOrder = 1,
									padding = if FFlagAppChatExtendConversationListRowDividers
										then { right = udim_2 }
										else nil,
								},
								{
									info = React.createElement(
										Foundation.View,
										{
											tag = "col align-y-center fill gap-xxsmall size-0-full clip",
											LayoutOrder = 1,
										},
										{
											title = React.createElement(Foundation.Text, {
												tag = "size-full-0 auto-y text-title-large text-align-x-left text-truncate-end content-default",
												Name = "title",
												Text = props.titleText or "",
												LayoutOrder = 1,
											}),
											subtitle = React.createElement(Foundation.Text, {
												tag = "size-full-0 auto-y text-body-small text-align-x-left text-truncate-end content-default",
												Name = "subTitle",
												Text = props.subTitleText or "",
												LayoutOrder = 2,
											}),
										}
									),

									chevron = React.createElement(Foundation.View, {
										tag = {
											["row align-y-center size-0-full auto-x"] = FFlagAppChatAlignCustomConversationListRowChevron,
											["row align-x-center align-y-center size-1200-full"] = not FFlagAppChatAlignCustomConversationListRowChevron,
										},
										LayoutOrder = 2,
									}, {
										icon = React.createElement(Foundation.Icon, {
											name = Foundation.Enums.IconName.ChevronLargeRight,
											size = Foundation.Enums.IconSize.Medium,
											style = tokens.Color.Content.Emphasis,
										}),
									}),
								}
							),

							divider = if not FFlagAppChatRemoveConversationListDivider
								then React.createElement(
									Foundation.View,
									{ tag = "size-full-0 auto-y", Name = "divider", LayoutOrder = 2 },
									{
										line = React.createElement(Foundation.Divider),
									}
								)
								else nil,
						}
					),
				}),
			}
		),
	})
end

return React.memo(CustomConversationListRow)