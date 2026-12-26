local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent

local React = require(parent2.React)
local Foundation = require(parent2.Foundation)
local ActionText = require(script.Parent.ActionText)

local function ControlActionRow(props)
	local tokens = Foundation.Hooks.useTokens()
	return React.createElement(Foundation.View, {
		tag = "row align-y-center gap-small size-full-0 auto-y",
		LayoutOrder = props.layoutOrder,
		testId = props.testId .. "Row",
	}, {
		ActionTextContainer = React.createElement(Foundation.View, {
			Size = UDim2.new(1, -props.iconWidth - tokens.Gap.Small, 0, 0),
			tag = "auto-y",
			LayoutOrder = if props.layoutOrderReversed then 2 else 1,
			testId = props.testId .. "Container",
		}, {
			ActionText = React.createElement(ActionText, {
				actionLabels = props.actionLabels,
				textVariant = props.textVariant,
				textXAlignment =
					if props.layoutOrderReversed then Enum.TextXAlignment.Left else Enum.TextXAlignment.Right,
				testId = props.testId,
			}),
		}),
		IconRow = props.icon,
	})
end

return React.memo(ControlActionRow)