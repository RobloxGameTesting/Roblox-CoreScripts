local Foundation = script:FindFirstAncestor("Foundation")

local Types = require(Foundation.Components.Types)

local function withCommonProps(props, state)
	if type(state) == "table" then
		state.AnchorPoint = props.AnchorPoint

		state.LayoutOrder = props.LayoutOrder

		state.Position = props.Position

		state.Visible = props.Visible

		state.ZIndex = props.ZIndex

		state.onAbsoluteSizeChanged = props.onAbsoluteSizeChanged

		state.onAbsolutePositionChanged = props.onAbsolutePositionChanged

		state.testId = props.testId
	end
	return state
end

return withCommonProps