local AvatarExperienceUIKit = script:FindFirstAncestor("AvatarExperienceUIKit")
local parent = AvatarExperienceUIKit.Parent
local React = require(parent.React)

local useDesignTokens = require(parent.Style).useDesignTokens
local RoactGamepad = require(parent.RoactGamepad)

local forwardRef = React.forwardRef(function(props, ref)
	local horizontalMargin = props.horizontalMargin or 0
	local designTokens = useDesignTokens()

	return React.createElement(RoactGamepad.Focusable.Frame, {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ref = ref,
		NextSelectionUp = props.NextSelectionUp,
		NextSelectionDown = props.NextSelectionDown,
		NextSelectionRight = props.NextSelectionRight,
		NextSelectionLeft = props.NextSelectionLeft,
		onFocusGained = props.onFocusGained,
	}, {
		GradientBackground = if props.hasBackground
			then React.createElement("Frame", {
				Size = UDim2.new(1, horizontalMargin * 2, 1, 0),
				Position = UDim2.new(0, -horizontalMargin, 0, 0),
				BorderSizePixel = 0,
				BackgroundColor3 = Color3.new(1, 1, 1),
				ZIndex = -1,
			}, {
				Gradient = React.createElement("UIGradient", {
					Rotation = 90,
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, designTokens.Color.Surface.Surface_200.Color3),
						ColorSequenceKeypoint.new(1, designTokens.Color.Surface.Surface_0.Color3),
					}),
				}),
			})
			else nil,

		WidgetListItemPadding = if props.padding
			then React.createElement("UIPadding", {
				PaddingBottom = props.padding.bottom,
				PaddingTop = props.padding.top,
				PaddingRight = props.padding.right,
				PaddingLeft = props.padding.left,
			})
			else nil,

		Widget = React.createElement(React.Fragment, nil, props.children),
	})
end)

return forwardRef