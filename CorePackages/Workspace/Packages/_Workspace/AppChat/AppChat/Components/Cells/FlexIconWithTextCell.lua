local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Cryo = require(parent.Cryo)
local React = require(parent.React)
local memo = React.memo

local UIBlox = require(parent.UIBlox)
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local BaseCell = require(script.Parent.BaseCell)

local testStyle = require(AppChat.SocialLibraries).Components.TestStyle

local types = require(AppChat.types)

local v = {
	Text = "titleText",
	primaryIconSize = 32,
	isDisabled = false,
	topPadding = 8,
	bottomPadding = 8,
	widthScale = 1,
	widthOffset = 0,

	onActivated = function()
		print("FlexIconWithTextCell onActivated")
	end,
	secondaryIcon = "",
	secondaryIconSize = 24,
	iconCellWidth = 60,
	LayoutOrder = 0,

	style = testStyle,
	BackgroundTransparency = nil,
	showDivider = true,
}

local function FlexIconWithTextCell(p)
	local union = Cryo.Dictionary.union(v, p)
	local style = union.style
	local theme = style.Theme
	local font = style.Font
	local tokens = useTokens()
	local flag = union.primaryIcon == nil

	return React.createElement(BaseCell, {
		Size = UDim2.new(1, union.widthOffset, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = theme.BackgroundDefault.Color,
		BackgroundTransparency = union.BackgroundTransparency or theme.BackgroundDefault.Transparency,
		onPressedBackgroundColor3 = theme.BackgroundOnPress.Color,
		onPressedBackgroundTransparency = theme.BackgroundOnPress.Transparency,
		LayoutOrder = union.LayoutOrder,
		onActivated = union.onActivated,
		showDivider = union.showDivider,
		dividerColor3 = theme.Divider.Color,
		dividerTransparency = theme.Divider.Transparency,
		isDisabled = union.isDisabled,
		avatarCircleCellWidth = union.iconCellWidth,
	}, {
		leftFrame = React.createElement("Frame", {
			Size = UDim2.new(1, -union.iconCellWidth, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			LayoutOrder = 1,
		}, {
			leftListLayout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center,
			}),
			leftFramePadding = React.createElement("UIPadding", {
				PaddingTop = UDim.new(0, union.topPadding),
				PaddingBottom = UDim.new(0, union.bottomPadding),
			}),
			imageFrame = if not flag
				then React.createElement("Frame", {
					Size = UDim2.new(0, union.iconCellWidth, 0, union.primaryIconSize),
					BackgroundTransparency = 1,
					LayoutOrder = 1,
				}, {
					primaryIcon = React.createElement(ImageSetLabel, {
						Position = UDim2.fromScale(0.5, 0.5),
						AnchorPoint = Vector2.new(0.5, 0.5),
						Image = union.primaryIcon,
						BorderSizePixel = 0,
						Size = UDim2.new(0, union.primaryIconSize, 0, union.primaryIconSize),
						ImageColor3 = theme.IconEmphasis.Color,
						BackgroundTransparency = 1,
					}),
				})
				else nil,

			textFrame = React.createElement("Frame", {
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				LayoutOrder = 2,
			}, {
				uiListLayout = React.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					SortOrder = Enum.SortOrder.LayoutOrder,
					VerticalAlignment = Enum.VerticalAlignment.Center,
				}),
				titleText = React.createElement("TextLabel", {
					Size = UDim2.new(1, if flag then 0 else -union.iconCellWidth, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					Text = union.Text,
					TextSize = font.Header2.RelativeSize * font.BaseSize,
					FontFace = normalizeFontFace(tokens.Typography.TitleLarge.Font),
					TextColor3 = theme.TextEmphasis.Color,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextWrapped = true,
					BackgroundTransparency = 1,
					LayoutOrder = 2,
				}),
				subTitleText = if union.SubTitleText
					then React.createElement("TextLabel", {
						Size = UDim2.new(1, if flag then 0 else -union.iconCellWidth, 0, 0),
						AutomaticSize = Enum.AutomaticSize.Y,
						Text = union.SubTitleText,
						TextSize = font.BodySmall.RelativeSize * font.BaseSize,
						FontFace = normalizeFontFace(tokens.Typography.BodySmall.Font),
						TextColor3 = theme.TextDefault.Color,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextWrapped = true,
						BackgroundTransparency = 1,
						LayoutOrder = 3,
					})
					else nil,
			}),
		}),

		rightFrame = if union.secondaryIcon
			then React.createElement("Frame", {
				Size = UDim2.fromOffset(union.iconCellWidth, union.iconCellWidth),
				BackgroundTransparency = 1,
				LayoutOrder = 1,
			}, {
				secondaryIcon = React.createElement("ImageLabel", {
					Position = UDim2.fromScale(0.5, 0.5),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Image = union.secondaryIcon,
					BackgroundTransparency = 1,
					Size = UDim2.fromOffset(union.secondaryIconSize, union.secondaryIconSize),
				}),
			})
			else nil,
	})
end

return memo(FlexIconWithTextCell)