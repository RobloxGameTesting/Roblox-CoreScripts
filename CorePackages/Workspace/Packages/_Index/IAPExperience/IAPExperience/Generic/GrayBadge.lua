local parent = script.Parent.Parent
local parent2 = parent.Parent

local React = require(parent2.React)

local Foundation = require(parent2.Foundation)
local Text = Foundation.Text
local View = Foundation.View
local Icon = Foundation.Icon
local IconSize = Foundation.Enums.IconSize

return function(props)
	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "row align-x-center align-y-center gap-xsmall size-600 auto-x padding-x-small radius-circle bg-shift-300",
	}, {
		Icon = if props.iconName
			then React.createElement(Icon, {
				LayoutOrder = 1,
				name = props.iconName,
				size = IconSize.XSmall,
				tag = "content-emphasis",
			})
			else nil,

		Text = React.createElement(Text, {
			LayoutOrder = 2,
			Text = props.Text,
			tag = "auto-xy text-caption-small text-align-x-center content-emphasis",
		}),
	})
end