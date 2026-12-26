local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)
local Constants = require(Package.Constants)
local Foundation = require(parent.Foundation)
local TouchControlsEnum = require(Package.Enums.TouchControlsEnum)

local Text = Foundation.Text
local View = Foundation.View
local Icon = Foundation.Icon
local useTokens = Foundation.Hooks.useTokens
local useLocalizedLabels = require(Package.Hooks.useLocalizedLabels)

return function(props)
	local tokens = useTokens()
	local localizedLabels = useLocalizedLabels({ action = props.action })

	local actionComponent = React.createElement(
		View,
		{
			tag = "auto-xy padding-x-large padding-y-xsmall radius-large",
			backgroundStyle = tokens.Color.Extended.Gray.Gray_600,
			LayoutOrder = 1,
		},
		{
			InnerAction = React.createElement(Text, {
				tag = "auto-xy text-title-small text-align-x-center",
				textStyle = tokens.Color.Extended.White.White_100,
				Text = localizedLabels.action,
			}),
		}
	)

	local name = Constants.HELP_PAGE.TOUCH_ENUM_TO_ICON[props.touchInput]

	local innerIcon = name and React.createElement(Icon, {
		name = name,
		size = tokens.Size.Size_1200,
	})

	local iconComponent = name and React.createElement(
		View,
		{ tag = "auto-xy", LayoutOrder = 2 },
		{ InnerIcon = innerIcon }
	) or nil

	return React.createElement(View, {
		tag = "col align-x-center gap-small auto-xy",
		LayoutOrder = props.layoutOrder,
	}, {
		actionComponent = actionComponent,
		iconComponent = iconComponent,
	})
end