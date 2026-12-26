local App = script:FindFirstAncestor("App")
local parent = App.Parent
local parent2 = parent.Parent

local React = require(parent2.React)
local ImagesTypes = require(App.ImageSet.ImagesTypes)
local IconSize = require(App.ImageSet.Enum.IconSize)
local getIconSize = require(App.ImageSet.getIconSize)
local StatWidget = require(App.Indicator.StatWidget)
local Fonts = require(App.Style.Fonts)
local useStyle = require(parent.Core.Style.useStyle)
local GetTextSize = require(parent.Core.Text.GetTextSize)
local GetFontFromFontStyle = require(parent.Core.Text.GetFontFromFontStyle)
local UIBloxConfig = require(parent.UIBloxConfig)
local StyleTypes = require(parent.App.Style.StyleTypes)

local iconSize = getIconSize(IconSize.Large)

local function getTextWidth(text, p, style) -- 2 equivalent calls inferred from this helper
	local baseSize = style.Font.BaseSize
	local product = p.RelativeSize * baseSize
	local vector2 = Vector2.new(10000, 10000)
	local font = GetFontFromFontStyle(p)
	return GetTextSize(text, product, font, vector2).X
end

local function getMeasuredSectionWidth(p, style) -- 2 equivalent calls inferred from this helper
	local iconSize2 = if UIBloxConfig.enableScalingForSomeEdpIcons then getIconSize(IconSize.Large, style) else iconSize
	local textWidth = getTextWidth(p.countText, style.Font.Title, style) -- inferred equivalent call
	local textWidth2 = getTextWidth(p.labelText, style.Font.CaptionHeader, style) -- inferred equivalent call
	return math.max(textWidth, textWidth2) + iconSize2 + 12
end

local function PlayerCount(props)
	local style = useStyle()

	local measuredSectionWidth = getMeasuredSectionWidth(props.countLeft, style) -- inferred equivalent call
	local measuredSectionWidth2 = getMeasuredSectionWidth(props.countRight, style) -- inferred equivalent call
	local xScale = measuredSectionWidth / (measuredSectionWidth + measuredSectionWidth2)
	local xScale2 = 1 - xScale

	local countLeft = props.countLeft
	local countRight = props.countRight

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		LayoutOrder = props.layoutOrder,
		AutomaticSize = Enum.AutomaticSize.Y,
	}, {
		LeftSection = React.createElement(StatWidget, {
			countText = countLeft.countText,
			labelText = countLeft.labelText,
			icon = countLeft.icon,
			layoutOrder = 1,
			position = UDim2.new(0, 0, 0, 0),
			anchorPoint = Vector2.new(0, 0),
			size = UDim2.new(xScale, 0, 1, 0),
			horizontalAlignment = Enum.HorizontalAlignment.Left,
			styleProps = if UIBloxConfig.enableScalingForSomeEdpIcons
				then {
					iconSize = math.floor(getIconSize(IconSize.Large, style)),
				}
				else nil,
		}),

		RightSection = React.createElement(StatWidget, {
			countText = countRight.countText,
			labelText = countRight.labelText,
			icon = countRight.icon,
			layoutOrder = 2,
			position = UDim2.new(1, 0, 0, 0),
			anchorPoint = Vector2.new(1, 0),
			size = UDim2.new(xScale2, 0, 1, 0),
			horizontalAlignment = Enum.HorizontalAlignment.Right,
			styleProps = if UIBloxConfig.enableScalingForSomeEdpIcons
				then {
					iconSize = math.floor(getIconSize(IconSize.Large, style)),
				}
				else nil,
		}),
	})
end

return PlayerCount