local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local Icon = Foundation.Icon
local Text = Foundation.Text
local View = Foundation.View

local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local StateLayerAffordance = Foundation.Enums.StateLayerAffordance

local function TurnWorkHeader(props)
	local tokens = Foundation.Hooks.useTokens()

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		ref = props.summaryRef,
		onActivated = props.onActivated,
		stateLayer = { affordance = StateLayerAffordance.None },
		tag = "row align-y-top gap-xsmall size-full-0 auto-y padding-y-xxsmall",
		testId = "ChatTurnBlock.TurnWork.Header",
	}, {
		Marker = React.createElement(View, {
			LayoutOrder = 1,
			Size = UDim2.fromOffset(tokens.Size.Size_500, tokens.Size.Size_500),
			tag = "align-x-center align-y-center",
		}, {
			Chevron = React.createElement(Icon, {
				name = if props.isExpanded then IconName.ChevronLargeDown else IconName.ChevronLargeRight,
				size = IconSize.XSmall,
				style = tokens.Color.Content.Muted,
				testId = "ChatTurnBlock.TurnWork.Header.Chevron",
			}),
		}),
		Label = React.createElement(Text, {
			LayoutOrder = 2,
			Text = props.text,
			tag = "fill auto-y text-body-medium text-wrap text-align-x-left content-muted",
			testId = "ChatTurnBlock.TurnWork.Header.Label",
		}),
	})
end

return TurnWorkHeader