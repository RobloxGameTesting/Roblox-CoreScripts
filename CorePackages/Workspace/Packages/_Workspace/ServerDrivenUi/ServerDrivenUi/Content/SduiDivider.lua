local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")

local parent = ServerDrivenUi.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens

local FFlagSduiDividerThemeAwareStroke = require(parent.SharedFlags).FFlagSduiDividerThemeAwareStroke

local function SduiDivider(props)
	local tokens = if FFlagSduiDividerThemeAwareStroke then useTokens() else nil
	local size = props.size
	local layoutOrder = props.layoutOrder
	local position = props.position
	local anchorPoint = props.anchorPoint
	local backgroundColor3 = props.backgroundColor3
	local backgroundTransparency = props.backgroundTransparency

	return React.createElement("Frame", {
		Size = size or UDim2.new(1, 0, 0, 1),
		LayoutOrder = layoutOrder,
		Position = position,
		AnchorPoint = anchorPoint,
		BackgroundColor3 = if FFlagSduiDividerThemeAwareStroke
			then backgroundColor3 or tokens.Color.Stroke.Default.Color3
			else backgroundColor3 or Color3.new(1, 1, 1),
		BackgroundTransparency = if FFlagSduiDividerThemeAwareStroke
			then backgroundTransparency or tokens.Color.Stroke.Default.Transparency
			else backgroundTransparency or 0.85,
		BorderSizePixel = 0,
		[React.Tag] = "data-testid=--sdui-divider",
	})
end

return React.memo(SduiDivider)