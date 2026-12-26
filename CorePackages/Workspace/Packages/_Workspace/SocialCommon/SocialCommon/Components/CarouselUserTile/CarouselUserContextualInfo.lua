local SocialCommon = script:FindFirstAncestor("SocialCommon")
local parent = SocialCommon.Parent
local React = require(parent.React)
local Cryo = require(parent.Cryo)

local UIBlox = require(parent.UIBlox)
local useStyle = UIBlox.Core.Style.useStyle
local StyledTextLabel = UIBlox.App.Text.StyledTextLabel
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local Images = UIBlox.App.ImageSet.Images
local IconSize = UIBlox.App.Constant.IconSize
local useTextSizeOffset = UIBlox.Core.Style.useTextSizeOffset

local Text = require(parent.AppCommonLib).Text

local Constants = require(script.Parent.Constants)

local v = {
	maxNumberOfLines = Constants.LINES_MAX,
	lineWidth = Constants.TILE_SIZE,
}

function CarouselUserContextualInfo(p)
	local joined = Cryo.Dictionary.join(v, p)
	local icon = joined.icon
	local label = joined.label
	local style = useStyle()
	local textSizeOffset = useTextSizeOffset()
	local theme = style.Theme
	local font = style.Font
	local labelFont = label.font or font.CaptionBody
	local text = label.text

	local xOffset = icon and joined.lineWidth - (IconSize.Small + 2) or joined.lineWidth

	local yOffset = React.useMemo(function(): number
		local product = (font.BaseSize * labelFont.RelativeSize + textSizeOffset) * joined.maxNumberOfLines
		return math.min(
			product,
			Text.GetTextHeight(text or "", labelFont.Font, font.BaseSize * labelFont.RelativeSize, xOffset)
		)
	end, {
		labelFont.Font,
		font.BaseSize,
		labelFont.RelativeSize,
		joined.maxNumberOfLines,
		text,
		textSizeOffset,
		xOffset,
	})

	return React.createElement("Frame", {
		LayoutOrder = joined.layoutOrder,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, 0),
	}, {
		UIListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 2),
		}),
		IconFrame = if icon and icon.path
			then React.createElement("Frame", {
				Size = UDim2.fromOffset(IconSize.Small, IconSize.Small),
				BackgroundTransparency = 1,
			}, {
				layout = React.createElement("UIListLayout", {
					VerticalAlignment = Enum.VerticalAlignment.Top,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
				}),
				ImageLabel = React.createElement(ImageSetLabel, {
					LayoutOrder = 1,
					BackgroundTransparency = 1,
					Image = Images[icon.path],
					ImageColor3 = icon.color or theme.IconDefault.Color,
					ImageTransparency = icon.transparency or theme.IconDefault.Transparency,
					Size = icon.size or UDim2.fromOffset(IconSize.Small, IconSize.Small),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
				}),
			})
			else nil,

		ContextualText = if text
			then React.createElement(StyledTextLabel, {
				layoutOrder = 2,
				size = UDim2.fromOffset(xOffset, yOffset),
				lineHeight = 1,
				text = text,
				textXAlignment = Enum.TextXAlignment.Left,
				textYAlignment = Enum.TextYAlignment.Top,
				textTruncate = Enum.TextTruncate.AtEnd,
				fontStyle = labelFont,
				colorStyle = label.colorStyle or theme.SecondaryContent,
				fluidSizing = false,
				richText = false,
			})
			else nil,
	})
end

return CarouselUserContextualInfo