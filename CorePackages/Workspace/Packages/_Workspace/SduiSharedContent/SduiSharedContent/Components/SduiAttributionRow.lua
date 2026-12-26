local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local View = Foundation.View
local Icon = Foundation.Icon
local Image = Foundation.Image
local Text = Foundation.Text
local useTokens = Foundation.Hooks.useTokens

local function SduiAttributionRow(props)
	local layoutOrder = props.layoutOrder
	local zIndex = props.zIndex
	local position = props.position
	local size = props.size

	local tokens = useTokens()

	local titleFontStyle = props.titleFontStyle or tokens.Typography.TitleMedium
	local subtitleFontStyle = props.subtitleFontStyle or tokens.Typography.BodyMedium

	return React.createElement(View, {
		tag = "row size-full-0 auto-y align-y-center align-x-left gap-medium",
		ZIndex = zIndex,
		Position = position,
		LayoutOrder = layoutOrder,
		Active = props.onActivated ~= nil,
		onActivated = props.onActivated,
		selection = { Selectable = false },
		Size = size or UDim2.new(1, 0, 0, tokens.Size.Size_1000),
		testId = props.testId,
		stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None },
	}, {
		Image = props.image and React.createElement(Image, {
			tag = "radius-medium",
			Image = props.image,
			Size = props.imageSize or UDim2.new(0, tokens.Size.Size_1000, 0, tokens.Size.Size_1000),
			LayoutOrder = 1,
		}),
		TextContainer = React.createElement(
			View,
			{ LayoutOrder = 2, tag = "col auto-xy fill" },
			{
				Title = React.createElement(Text, {
					LayoutOrder = 1,
					Text = props.title,
					TextWrapped = props.titleTextWrap,
					TextTruncate = props.titleTextTruncate or Enum.TextTruncate.SplitWord,
					textStyle = props.titleTextColor or tokens.DarkMode.Content.Emphasis,
					fontStyle = props.titleFontStyle or titleFontStyle,
					tag = "auto-xy text-align-x-left",
					Size = props.textContainerSize or UDim2.new(1, 0, 0, tokens.Size.Size_500),
				}),
				SubtitleContainer = React.createElement(View, {
					LayoutOrder = 2,
					Size = props.textContainerSize or UDim2.new(1, 0, 0, tokens.Size.Size_500),
					onActivated = props.subtitleOnActivated,
					tag = {
						["row size-full-0 auto-y"] = true,
						["align-y-center gap-xsmall"] = props.subtitleIconName ~= nil,
					},
				}, {
					Subtitle = React.createElement(Text, {
						LayoutOrder = 1,
						Text = props.subtitle,
						onActivated = props.subtitleOnActivated,
						fontStyle = props.subtitleFontStyle or subtitleFontStyle,
						textStyle = props.subtitleTextColor or tokens.DarkMode.Content.Emphasis,
						TextWrapped = props.subtitleTextWrap,
						TextTruncate = props.subtitleTextTruncate or Enum.TextTruncate.SplitWord,
						tag = "auto-xy text-align-x-left",
					}),
					Icon = if props.subtitleIconName and props.subtitleBackgroundIconName
						then React.createElement(
							View,
							{ LayoutOrder = 2, tag = "auto-xy" },
							{
								BackgroundIcon = React.createElement(Icon, {
									size = if props.subtitleIconSize then props.subtitleIconSize else nil,
									name = props.subtitleBackgroundIconName,
									style = if props.subtitleBackgroundIconStyle
										then props.subtitleBackgroundIconStyle
										else tokens.Color.System.Emphasis,
								}),
								ForegroundIcon = React.createElement(Icon, {
									size = if props.subtitleIconSize then props.subtitleIconSize else nil,
									variant = if props.subtitleIconVariant then props.subtitleIconVariant else nil,
									name = props.subtitleIconName,
									style = props.subtitleIconStyle,
								}),
							}
						)
						elseif props.subtitleIconName
						then React.createElement(Icon, {
							LayoutOrder = 2,
							size = if props.subtitleIconSize then props.subtitleIconSize else nil,
							name = props.subtitleIconName,
							variant = if props.subtitleIconVariant then props.subtitleIconVariant else nil,
							style = if props.subtitleIconStyle
								then props.subtitleIconStyle
								else tokens.Color.System.Emphasis,
						})
						else nil,
				}),

				Caption = if props.caption
					then React.createElement(Text, {
						LayoutOrder = 3,
						Text = props.caption,
						textStyle = props.captionTextColor or tokens.Color.Content.Default,
						fontStyle = props.captionFontStyle or tokens.Typography.CaptionBody,
						tag = "auto-xy text-align-x-left text-truncate-split-word",
						Size = props.textContainerSize,
					})
					else nil,
			}
		),

		RightButtonContent = props.rightButtonContent and React.createElement(
			View,
			{ LayoutOrder = 3, tag = "auto-xy row" },
			{ ButtonContent = props.rightButtonContent }
		),
	})
end

return React.memo(SduiAttributionRow)