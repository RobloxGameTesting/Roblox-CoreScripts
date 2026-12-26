local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local StatusIndicator = Foundation.StatusIndicator
local View = Foundation.View

local StatusIndicatorShape = Foundation.Enums.StatusIndicatorShape
local StatusIndicatorVariant = Foundation.Enums.StatusIndicatorVariant
local useTokens = Foundation.Hooks.useTokens

local function AttentionDotSlot(props)
	local size_800 = useTokens().Size.Size_800

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		Size = UDim2.fromOffset(size_800, size_800),
		tag = "align-x-center align-y-center",
	}, {
		AttentionDot = React.createElement(StatusIndicator, {
			variant = StatusIndicatorVariant.Emphasis,
			shape = StatusIndicatorShape.Circle,
			testId = props.testId,
		}),
	})
end

return AttentionDotSlot