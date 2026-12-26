local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local useStyle = UIBlox.Core.Style.useStyle
local useTextSizeOffset = UIBlox.Core.Style.useTextSizeOffset
local useChatPagePadding = require(AppChat.Contexts.ChatPagePadding.useChatPagePadding)
local Foundation = require(parent.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local getBoldTextTheme = require(script.Parent.Utils.getBoldTextTheme)
local Images = UIBlox.App.ImageSet.Images
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local IconSize = UIBlox.App.Constant.IconSize
local FFlagDebugAppChatEnableDomLocators = require(AppChat.Flags.FFlagDebugAppChatEnableDomLocators)
local FFlagAppChatRemoveConversationListDivider = require(AppChat.Flags.FFlagAppChatRemoveConversationListDivider)

local iconsnavigationpushRight = Images["icons/navigation/pushRight"]

function CustomConversationListEntry(props)
	local style = useStyle()
	local boldTextTheme = getBoldTextTheme(style)
	local textSizeOffset = useTextSizeOffset()
	local chatPagePadding = useChatPagePadding()

	local onActivated = props.onActivated

	local titleText = props.titleText
	local transparency = boldTextTheme.Theme.TextEmphasis.Transparency
	local color = boldTextTheme.Theme.TextEmphasis.Color
	local textSize = boldTextTheme.Font.Header2.RelativeSize * boldTextTheme.Font.BaseSize
	local yOffset = textSize + textSizeOffset
	local subTitleText = props.subTitleText
	local textDefaultTransparency = style.Theme.TextDefault.Transparency
	local textDefaultColor = style.Theme.TextDefault.Color
	local textSize2 = style.Font.CaptionBody.RelativeSize * style.Font.BaseSize
	local yOffset2 = textSize2 + textSizeOffset

	local v = IconSize.Regular + 12
	local xOffset = 60 - (60 - IconSize.Regular) / 2

	local view = Foundation.View
	return React.createElement(view, {
		Size = UDim2.new(1, 0, 0, props.entryHeight),
		BackgroundColor3 = style.Theme.BackgroundDefault.Color,
		BackgroundTransparency = style.Theme.BackgroundDefault.Transparency,
		onActivated = onActivated,
		testId = if FFlagDebugAppChatEnableDomLocators then props.testId else nil,
	}, {
		leftAlign = React.createElement("Frame", {
			Size = UDim2.new(1, -v, 1, 0),
			BackgroundTransparency = 1,
		}, {
			padding = React.createElement("UIPadding", {
				PaddingLeft = UDim.new(0, chatPagePadding.left),
			}),

			layout = React.createElement("UIListLayout", {
				VerticalAlignment = Enum.VerticalAlignment.Center,
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),

			iconHolder = React.createElement("Frame", {
				Size = UDim2.new(0, xOffset, 1, 0),
				BackgroundTransparency = 1,
				LayoutOrder = 0,
			}, {
				layout = React.createElement("UIListLayout", {
					VerticalAlignment = Enum.VerticalAlignment.Center,
					HorizontalAlignment = Enum.HorizontalAlignment.Left,
				}),

				icon = React.createElement(ImageSetLabel, {
					BackgroundColor3 = boldTextTheme.Theme.BackgroundUIDefault.Color,
					BackgroundTransparency = boldTextTheme.Theme.BackgroundUIDefault.Transparency,
					BorderSizePixel = 0,
					Size = UDim2.new(0, IconSize.Regular, 0, IconSize.Regular),
					ScaleType = Enum.ScaleType.Stretch,
					Image = props.entryIcon,
					ImageColor3 = style.Theme.IconEmphasis.Color,
					ImageTransparency = style.Theme.IconEmphasis.Transparency,
				}, {
					corner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
				}),
			}),

			centerContent = React.createElement("Frame", {
				Size = UDim2.new(1, -60, 1, 0),
				BackgroundTransparency = 1,
				LayoutOrder = 1,
			}, {
				layout = React.createElement("UIListLayout", {
					VerticalAlignment = Enum.VerticalAlignment.Center,
					HorizontalAlignment = Enum.HorizontalAlignment.Left,
					FillDirection = Enum.FillDirection.Vertical,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, 2),
				}),

				title = React.createElement("TextLabel", {
					BackgroundTransparency = 1,
					Size = UDim2.new(1, 0, 0, yOffset),
					TextSize = textSize,
					TextColor3 = color,
					TextTransparency = transparency,
					FontFace = normalizeFontFace(style.Tokens.Typography.TitleLarge.Font),
					Text = titleText or "",
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextXAlignment = Enum.TextXAlignment.Left,
					LayoutOrder = 1,
				}),

				subTitle = React.createElement("TextLabel", {
					BackgroundTransparency = 1,
					Size = UDim2.new(1, 0, 0, yOffset2),
					TextSize = textSize2,
					TextColor3 = textDefaultColor,
					TextTransparency = textDefaultTransparency,
					FontFace = normalizeFontFace(style.Tokens.Typography.BodySmall.Font),
					Text = subTitleText,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
					LayoutOrder = 2,
				}),
			}),
		}),

		rightAlign = React.createElement("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
		}, {
			layout = React.createElement("UIListLayout", {
				VerticalAlignment = Enum.VerticalAlignment.Center,
				HorizontalAlignment = Enum.HorizontalAlignment.Right,
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),

			padding = React.createElement("UIPadding", {
				PaddingRight = UDim.new(0, chatPagePadding.right),
			}),

			icon = React.createElement(ImageSetLabel, {
				LayoutOrder = 0,
				BackgroundTransparency = 1,
				Size = UDim2.new(0, IconSize.Regular, 0, IconSize.Regular),
				ScaleType = Enum.ScaleType.Stretch,
				Image = iconsnavigationpushRight,
				ImageColor3 = style.Theme.IconEmphasis.Color,
				ImageTransparency = style.Theme.IconEmphasis.Transparency,
			}),
		}),

		divider = if not FFlagAppChatRemoveConversationListDivider
			then React.createElement("Frame", {
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
			}, {
				layout = React.createElement("UIListLayout", {
					VerticalAlignment = Enum.VerticalAlignment.Bottom,
					HorizontalAlignment = Enum.HorizontalAlignment.Right,
				}),

				divider = React.createElement("Frame", {
					BackgroundTransparency = style.Theme.Divider.Transparency,
					BackgroundColor3 = style.Theme.Divider.Color,
					BorderSizePixel = 0,
					Size = UDim2.new(1, -xOffset, 0, 1),
				}),
			})
			else nil,
	})
end

return CustomConversationListEntry