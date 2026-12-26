local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent

local React = require(parent5.React)
local Foundation = require(parent5.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local useStyle = require(parent4.Core.Style.useStyle)
local StyleTypes = require(parent3.Style.StyleTypes)
local Fonts = require(parent3.Style.Fonts)

local FooterFrame = require(parent.FooterFrame)

local function getStyleProps(styleProps, style)
	local styleProps2 = styleProps or {}
	return {
		cornerRadius = styleProps2.cornerRadius,
		textColor = styleProps2.textColor or style.Theme.TextMuted,
		backgroundColor = styleProps2.backgroundColor,
		textXAlignment = styleProps2.textXAlignment or Enum.TextXAlignment.Left,
		textFont = styleProps2.textFont or style.Font.CaptionBody,
	}
end

local function TextFooter(props)
	local style = useStyle()
	local font = style.Font

	local styleProps = getStyleProps(props.styleProps, style)
	local cornerRadius = styleProps.cornerRadius
	local textColor = styleProps.textColor
	local backgroundColor = styleProps.backgroundColor
	local textXAlignment = styleProps.textXAlignment
	local textFont = styleProps.textFont

	return React.createElement(FooterFrame, props, {
		Text = React.createElement("TextLabel", {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = if backgroundColor then backgroundColor.Color else nil,
			BackgroundTransparency = if backgroundColor then backgroundColor.Transparency else 1,
			BorderSizePixel = 0,
			Text = props.text,
			TextXAlignment = textXAlignment,
			TextYAlignment = Enum.TextYAlignment.Center,
			FontFace = normalizeFontFace(textFont.Font),
			TextSize = font.BaseSize * textFont.RelativeSize,
			TextColor3 = textColor.Color,
			TextTransparency = textColor.Transparency,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, {
			UICorner = if cornerRadius
				then React.createElement("UICorner", { CornerRadius = UDim.new(0, cornerRadius) })
				else nil,
		}),
	})
end

return TextFooter