local GameJoinCard = script:FindFirstAncestor("GameJoinCard")
local parent = GameJoinCard.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local Text = Foundation.Text
local View = Foundation.View
local ControlState = Foundation.Enums.ControlState
local StateLayerAffordance = Foundation.Enums.StateLayerAffordance
local useTokens = Foundation.Hooks.useTokens

local function ViewProfileLink(props)
	local tokens = useTokens()
	local state, setState = React.useState(false)
	local onStateChanged = React.useCallback(function(p)
		setState(p == ControlState.Hover)
	end, {})

	return React.createElement(View, {
		Name = "ViewProfileButton",
		Size = UDim2.new(1, 0, 0, tokens.Size.Size_600),
		tag = "row align-x-center align-y-center",
		onActivated = props.onActivated,
		onStateChanged = onStateChanged,
		stateLayer = { affordance = StateLayerAffordance.None },
		LayoutOrder = props.LayoutOrder,
		testId = props.testId,
	}, {
		Label = React.createElement(Text, {
			Text = if state then `<u>{props.text}</u>` else props.text,
			RichText = true,
			tag = "auto-xy text-title-medium text-align-x-center content-emphasis",
		}),
	})
end

return ViewProfileLink