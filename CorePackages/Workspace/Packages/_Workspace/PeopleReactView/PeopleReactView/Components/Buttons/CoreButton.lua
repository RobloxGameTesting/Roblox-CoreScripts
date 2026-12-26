local PeopleReactView = script:FindFirstAncestor("PeopleReactView")
local parent = PeopleReactView.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local Signals = require(parent.Signals)

local View = Foundation.View
local Text = Foundation.Text
local Icon = Foundation.Icon
local IconSize = Foundation.Enums.IconSize
local useTokens = Foundation.Hooks.useTokens
local useSignalState = SignalsReact.useSignalState

local function CoreButton(props)
	local tokens = useTokens()

	local signalState = useSignalState(props.animatedIcon or Signals.createSignal(""))
	local signalState2 = useSignalState(props.buttonState or Signals.createSignal(false))

	local result = React.useMemo(function()
		if props.icon.off and props.buttonState then
			return signalState2 and props.icon.off or props.icon.on
		end
		return props.icon.on
	end, { signalState2, props.icon })

	local name = React.useMemo(function()
		if props.animatedIcon then
			return signalState
		end
		return result
	end, { signalState, result })

	return React.createElement(View, {
		tag = "size-0-1200 flex-x-fill grow radius-medium padding-x-small align-y-center row gap-xsmall bg-surface-200",
		onActivated = props.onActivated,
		LayoutOrder = props.LayoutOrder,
		ref = props.onMount,
	}, {
		IconContainer = React.createElement(
			View,
			{ tag = "size-1100 align-y-center align-x-center row", LayoutOrder = 1 },
			{
				Icon = React.createElement(Icon, {
					name = name,
					size = if props.isNewIcon then IconSize.Large else IconSize.Medium,
				}),
			}
		),
		Text = React.createElement(Text, {
			Text = props.text,
			textStyle = { Color3 = tokens.Color.Content.Default.Color3 },
			TextTruncate = Enum.TextTruncate.SplitWord,
			tag = "text-label-medium size-full text-align-x-left",
			LayoutOrder = 2,
		}),
	})
end

return CoreButton