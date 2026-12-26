local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local useTokens = Foundation.Hooks.useTokens
local FFlagFontFacePlayerList = require(parent.SharedFlags).FFlagFontFacePlayerList
local FormatStatString = require(Package.Common.FormatStatString)
local useStyle = UIBlox.Core.Style.useStyle
local useLayoutValues = require(Package.Common.useLayoutValues)

local function fn(props)
	local style = useStyle()
	local layoutValues = useLayoutValues()
	local tokens = if FFlagFontFacePlayerList then useTokens() else nil

	local statTextSize = layoutValues.StatTextSize
	local textDefault = style.Theme.TextDefault
	local textStyle = props.textStyle
	local color = if textStyle then textStyle.Color else textDefault.Color
	local transparency = if textStyle then textStyle.Transparency else textDefault.Transparency
	local strokeColor = if textStyle then textStyle.StrokeColor else nil
	local strokeTransparency = if textStyle and textStyle.StrokeTransparency then textStyle.StrokeTransparency else nil

	local v

	if layoutValues.IsTenFoot then
		v = if FFlagFontFacePlayerList then normalizeFontFace(layoutValues.StatFont) else layoutValues.StatFont
		if props.isTeamEntry then
			if FFlagFontFacePlayerList then
				v = normalizeFontFace(layoutValues.TeamStatFont)
			else
				v = layoutValues.TeamStatFont
			end
		end
	elseif FFlagFontFacePlayerList then
		v = normalizeFontFace(tokens.Typography.CaptionLarge.Font)
	else
		v = style.Font.CaptionHeader.Font
	end

	local props2 = React.useMemo(
		function()
			return {
				Text = props.statValue:map(function(value)
					return FormatStatString(value)
				end),
				Size = props.showStatTitle and UDim2.fromScale(1, 0.5) or UDim2.fromScale(1, 1),
				Position = props.showStatTitle and UDim2.fromScale(0, 0.5) or UDim2.fromScale(0, 0),
				Font = if FFlagFontFacePlayerList then nil else v,
				FontFace = if FFlagFontFacePlayerList then v else nil,
				TextSize = statTextSize,
				TextColor3 = color,
				TextTransparency = transparency,
				TextStrokeColor3 = strokeColor,
				TextStrokeTransparency = strokeTransparency,
				TextTruncate = Enum.TextTruncate.AtEnd,
				BackgroundTransparency = 1,
			}
		end,
		{
			props.showStatTitle,
			v,
			statTextSize,
			color,
			transparency,
			strokeColor,
			strokeTransparency,
		}
	)

	return React.createElement("Frame", {
		Size = UDim2.new(0, layoutValues.StatEntrySizeX, 1, 0),
		Position = UDim2.new(0, 0, 0, 0),
		BorderSizePixel = 0,
		LayoutOrder = props.layoutOrder,
		BackgroundTransparency = if props.backgroundStyle then props.backgroundStyle.Transparency else 1,
		BackgroundColor3 = if props.backgroundStyle then props.backgroundStyle.Color else nil,
	}, {
		PlayerStatDisplay = if props.showStatTitle and props.statName
			then React.createElement("Frame", {
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
			}, {
				StatTitle = React.createElement("TextLabel", {
					Text = props.statName,
					Size = UDim2.fromScale(1, 0.5),
					Position = UDim2.fromScale(0, 0),
					Font = if FFlagFontFacePlayerList then nil else layoutValues.TitleStatFont,
					FontFace = if FFlagFontFacePlayerList then normalizeFontFace(layoutValues.TitleStatFont) else nil,
					TextSize = statTextSize,
					TextColor3 = color,
					TextTransparency = transparency,
					TextStrokeColor3 = strokeColor,
					TextStrokeTransparency = strokeTransparency,
					TextTruncate = Enum.TextTruncate.AtEnd,
					BackgroundTransparency = 1,
				}),
				StatText = React.createElement("TextLabel", props2),
			})
			else React.createElement("TextLabel", props2),
		DoubleOverLay = if props.doubleOverlay and props.overlayStyle
			then React.createElement("Frame", {
				ZIndex = 1,
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = props.overlayStyle.Transparency,
				BackgroundColor3 = props.overlayStyle.Color,
				BorderSizePixel = 0,
			})
			else nil,

		OverlayFrame = if props.overlayStyle
			then React.createElement("Frame", {
				ZIndex = 2,
				Size = UDim2.new(1, 0, 1, 0),
				BorderSizePixel = 0,
				BackgroundTransparency = props.overlayStyle.Transparency,
				BackgroundColor3 = props.overlayStyle.Color,
			})
			else nil,
	})
end

return React.memo(fn)