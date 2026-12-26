local SocialCommon = script:FindFirstAncestor("SocialCommon")
local parent = SocialCommon.Parent

local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local Dash = require(parent.Dash)
local Text = require(parent.AppCommonLib).Text

local useStyle = UIBlox.Core.Style.useStyle
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local ImageSetButton = UIBlox.Core.ImageSet.ImageSetButton
local StyledTextLabel = UIBlox.App.Text.StyledTextLabel
local IconSize = UIBlox.App.Constant.IconSize
local Badge = UIBlox.App.Indicator.Badge
local Colors = UIBlox.App.Style.Colors

local useImpressionsTagger = require(parent.Impressions).useImpressionsTagger

local v = {
	badgeValue = nil,
	icon = "",
	labelText = "",
	onActivated = function() end,
	tileSize = 100,
	iconSize = IconSize.Large,
	borderThickness = 0,
	cornerRadius = UDim.new(0, 8),
	styleProps = {
		textXAlignment = Enum.TextXAlignment.Center,
		containFooterInTileSize = false,
	},
}

return function(options)
	local joined = Dash.join(v, options or {})
	local style = useStyle()
	local font = style.Font

	local styleProps = joined.styleProps
	local fontStyle = if styleProps.font then styleProps.font else font.CaptionHeader

	local product = font.BaseSize * fontStyle.RelativeSize
	local textHeight = Text.GetTextHeight(joined.labelText, fontStyle.Font, product)

	local difference = joined.tileSize - joined.borderThickness

	local v2 = difference
	if joined.styleProps.containFooterInTileSize then
		v2 = difference - textHeight * 2 - 8
	end

	local ref
	if joined.impressionsTag then
		ref = React.useRef(nil)
		useImpressionsTagger(ref, joined.impressionsTag, joined.LayoutOrder)
	end

	return React.createElement("Frame", {
		LayoutOrder = joined.LayoutOrder,
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.fromOffset(v2, 0),
		BackgroundTransparency = 1,
		ref = ref,
	}, {
		UIPadding = React.createElement("UIPadding", {
			PaddingTop = UDim.new(0, joined.borderThickness),
		}),
		UIListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			VerticalAlignment = Enum.VerticalAlignment.Bottom,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 8),
		}),
		Tile = React.createElement(ImageSetButton, {
			Size = UDim2.fromOffset(v2, v2),
			BackgroundColor3 = style.Theme.BackgroundUIDefault.Color,
			BackgroundTransparency = style.Theme.BackgroundUIDefault.Transparency,
			[React.Event.Activated] = joined.onActivated,
			LayoutOrder = 1,
		}, {
			UICorner = React.createElement("UICorner", { CornerRadius = joined.cornerRadius }),
			UIStroke = React.createElement("UIStroke", {
				Color = style.Theme.Divider.Color,
				Transparency = style.Theme.Divider.Transparency,
				Thickness = joined.borderThickness,
			}),
			Icon = React.createElement(ImageSetLabel, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				ImageTransparency = style.Theme.IconEmphasis.Transparency,
				ImageColor3 = Colors.White,
				Image = joined.icon,
				Size = UDim2.fromOffset(joined.iconSize, joined.iconSize),
				Position = UDim2.fromScale(0.5, 0.5),
			}),
			Badge = joined.badgeValue and React.createElement(Badge, {
				anchorPoint = Vector2.new(1, 0),
				position = UDim2.fromOffset(joined.tileSize - 8, 8),
				value = joined.badgeValue,
			}),
		}),
		Label = React.createElement(ImageSetButton, {
			BackgroundTransparency = 1,
			AutomaticSize = Enum.AutomaticSize.Y,
			Size = UDim2.fromScale(1, 0),
			[React.Event.Activated] = joined.onActivated,
			LayoutOrder = 2,
		}, {
			Text = React.createElement(StyledTextLabel, {
				text = joined.labelText,
				fontStyle = fontStyle,
				colorStyle = style.Theme.TextEmphasis,
				size = UDim2.fromOffset(v2, textHeight * 2),
				textTruncate = Enum.TextTruncate.AtEnd,
				textXAlignment = styleProps.textXAlignment,
				textYAlignment = Enum.TextYAlignment.Top,
				fluidSizing = false,
				richText = false,
				lineHeight = 1,
			}),
		}),
	})
end