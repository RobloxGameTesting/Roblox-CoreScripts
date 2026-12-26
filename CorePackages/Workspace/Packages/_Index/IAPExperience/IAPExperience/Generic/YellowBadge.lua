local parent = script.Parent.Parent
local parent2 = parent.Parent

local React = require(parent2.React)

local Foundation = require(parent2.Foundation)
local Text = Foundation.Text
local View = Foundation.View
local Image = Foundation.Image
local useTokens = Foundation.Hooks.useTokens

return function(props)
	local tokens = useTokens()
	local emphasis = tokens.LightMode.Content.Emphasis
	local color = Color3.fromRGB(239, 215, 140)

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "radius-circle padding-small row gap-xsmall align-y-center align-x-center auto-xy",
		backgroundStyle = {
			Color3 = color,
			Transparency = 0,
		},
	}, {
		Icon = if props.Icon
			then React.createElement(Image, {
				LayoutOrder = 1,
				Image = props.Icon,
				imageStyle = emphasis,
				tag = "size-300",
			})
			else nil,

		Text = React.createElement(Text, {
			LayoutOrder = 2,
			Text = props.Text,
			textStyle = emphasis,
			tag = "text-caption-small content-emphasis text-align-x-center auto-xy",
		}),
	})
end