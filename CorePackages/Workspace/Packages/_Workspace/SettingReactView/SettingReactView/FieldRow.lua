local parent = script.Parent
local parent2 = parent.Parent

local SettingsService = require(parent2.SettingsService)
local Foundation = require(parent2.Foundation)
local React = require(parent2.React)
local Field = require(parent.Field)
local ReactUtils = require(parent2.ReactUtils)
local SignalsReact = require(parent2.SignalsReact)
local View = Foundation.View
local Text = Foundation.Text
local createNextOrder = ReactUtils.createNextOrder
local useTokens = Foundation.Hooks.useTokens
local Enums = Foundation.Enums
local ControlState = Enums.ControlState
local StateLayerAffordance = Enums.StateLayerAffordance

return function(props)
	local tokens = useTokens()
	local nextOrder = createNextOrder()

	local udim = UDim2.fromScale(0.5, 1)
	local udim_2 = UDim2.fromScale(0.5, 1)
	local v = { Color3 = tokens.Color.Extended.Gray.Gray_700.Color3, Transparency = 0.9 }
	local v2 = { Color3 = v.Color3, Transparency = 1 }

	local backgroundStyle, setBackgroundStyle = React.useBinding(v2)
	local onStateChanged = React.useCallback(function(p)
		setBackgroundStyle(if p == ControlState.Default then v2 else v)
	end, { setBackgroundStyle })

	local visible = SignalsReact.useSignalBinding(props.subscribeVisible)

	return React.createElement(View, {
		tag = "auto-y row size-full-1300 radius-medium",
		backgroundStyle = backgroundStyle,
		onStateChanged = onStateChanged,
		stateLayer = { affordance = StateLayerAffordance.None },
		Visible = visible,
		LayoutOrder = props.layoutOrder,
	}, {
		LabelContainer = React.createElement(View, {
			tag = "auto-y gui-object-defaults col padding-left-small padding-y-large",
			Size = udim_2,
			LayoutOrder = nextOrder(),
		}, {
			Label = React.createElement(Text, {
				LayoutOrder = nextOrder(),
				tag = "auto-y grow size-full-0 text-align-x-left text-wrap text-label-large",
				textStyle = tokens.Color.Extended.White.White_100,
				Text = props.label,
			}),
			Padding = if props.description
				then React.createElement(View, {
					tag = "size-full-200",
					LayoutOrder = nextOrder(),
				})
				else nil,

			Description = if props.description
				then React.createElement(Text, {
					LayoutOrder = nextOrder(),
					tag = "auto-y size-full-0 text-align-x-left text-wrap text-label-small",
					textStyle = tokens.Color.Extended.White.White_80,
					Text = props.description,
				})
				else nil,
		}),

		FieldContainer = React.createElement(
			View,
			{ Size = udim, tag = "row align-x-right align-y-center", LayoutOrder = nextOrder() },
			{
				React.createElement(
					View,
					{ tag = "row align-x-center align-y-center auto-xy padding-right-small padding-y-medium" },
					React.createElement(Field, props)
				),
			}
		),
	})
end