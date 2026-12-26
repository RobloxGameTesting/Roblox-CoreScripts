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

	Size = UDim2.new(1, 0, 1, 0),

	onActivated = function()
		print("IconWithTextCell onActivated")
	end,
	secondaryIcon = "",
	secondaryIconSize = 24,
	iconCellWidth = 60,
	LayoutOrder = 0,

	style = Cryo.Dictionary.join(testStyle, {
		Tokens = {
			Color = { None = {} },
		},
	}),
	showDivider = true,
}

local function IconWithTextCell(props)
	local joined = Cryo.Dictionary.join(v, props)
	local style = joined.style
	local theme = style.Theme
	local font = style.Font
	local tokens = useTokens()
	local flag = joined.primaryIcon == nil

	return React.createElement(BaseCell, {
		Size = joined.Size,
		BackgroundColor3 = theme.BackgroundDefault.Color,
		BackgroundTransparency = style.Tokens.Color.None.Transparency,
		onPressedBackgroundColor3 = theme.BackgroundOnPress.Color,
		onPressedBackgroundTransparency = theme.BackgroundOnPress.Transparency,
		LayoutOrder = joined.LayoutOrder,
		onActivated = joined.onActivated,
		showDivider = joined.showDivider,
		dividerColor3 = theme.Divider.Color,
		dividerTransparency = theme.Divider.Transparency,
		isDisabled = joined.isDisabled,
		avatarCircleCellWidth = joined.iconCellWidth,
		testId = props.testId,
	}, {
		leftFrame = React.createElement("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.new(1, -joined.iconCellWidth, 1, 0),
			BackgroundTransparency = 1,
			LayoutOrder = 1,
		}, {
			leftListLayout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center,
			}),
			imageFrame = if not flag
				then React.createElement("Frame", {
					Size = UDim2.new(0, joined.iconCellWidth, 0, joined.primaryIconSize),
					BackgroundTransparency = 1,
					LayoutOrder = 1,
				}, {
					primaryIcon = React.createElement(ImageSetLabel, {
						Position = UDim2.fromScale(0.5, 0.5),
						AnchorPoint = Vector2.new(0.5, 0.5),
						Image = joined.primaryIcon,
						BorderSizePixel = 0,
						Size = UDim2.new(0, joined.primaryIconSize, 0, joined.primaryIconSize),
						ImageColor3 = theme.IconEmphasis.Color,
						BackgroundTransparency = 1,
					}),
				})
				else nil,

			text = React.createElement("TextLabel", {
				Size = UDim2.new(1, if flag then 0 else -joined.iconCellWidth, 1, 0),
				Text = joined.Text,
				TextSize = font.Header2.RelativeSize * font.BaseSize,
				FontFace = normalizeFontFace(tokens.Typography.TitleLarge.Font),
				TextColor3 = theme.TextEmphasis.Color,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				BackgroundTransparency = 1,
				LayoutOrder = 2,
			}),
		}),
		rightFrame = React.createElement("Frame", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.fromScale(1, 0.5),
			Size = UDim2.fromOffset(joined.iconCellWidth, joined.iconCellWidth),
			BackgroundTransparency = 1,
			LayoutOrder = 1,
		}, {
			secondaryIcon = joined.secondaryIcon and React.createElement("ImageLabel", {
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Image = joined.secondaryIcon,
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(joined.secondaryIconSize, joined.secondaryIconSize),
			}),
		}),
	})
end

return memo(IconWithTextCell)