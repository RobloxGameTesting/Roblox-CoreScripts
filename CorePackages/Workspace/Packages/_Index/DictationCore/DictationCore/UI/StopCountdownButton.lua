local DictationCore = script:FindFirstAncestor("DictationCore")
local parent = DictationCore.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)

local CountdownRing = require(script.Parent.CountdownRing)

local function StopCountdownButton(props)
	local countdownProgress = props.countdownProgress

	return React.createElement(Foundation.View, {
		tag = "auto-xy radius-circle",
		Visible = props.Visible,
		LayoutOrder = props.LayoutOrder,
		GroupTransparency = props.transparencyValue,
	}, {
		Progress = if countdownProgress ~= nil
			then React.createElement(CountdownRing, { countdownProgress = countdownProgress })
			else nil,

		Icon = React.createElement(Foundation.IconButton, {
			icon = Foundation.Enums.IconName.StopSmall,
			size = Foundation.Enums.InputSize.Small,
			variant = Foundation.Enums.ButtonVariant.Utility,
			isCircular = true,
			onActivated = props.onActivated,
		}),
	})
end

return React.memo(StopCountdownButton)