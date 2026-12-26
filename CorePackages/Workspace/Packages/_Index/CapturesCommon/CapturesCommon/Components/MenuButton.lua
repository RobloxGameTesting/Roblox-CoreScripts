local parent = script.Parent.Parent
local parent2 = parent.Parent

local Foundation = require(parent2.Foundation)
local React = require(parent2.React)

local View = Foundation.View
local Button = Foundation.Button
local ButtonSize = Foundation.Enums.ButtonSize
local ButtonVariant = Foundation.Enums.ButtonVariant

local function MenuButton(props)
	return React.createElement(View, {
		AnchorPoint = props.AnchorPoint,
		LayoutOrder = props.LayoutOrder,
		Position = props.Position,
		tag = "bg-action-subtle align-x-center align-y-center auto-xy padding-bottom-medium",
	}, {
		ShowMoreButton = React.createElement(Button, {
			onActivated = props.onActivated,
			size = ButtonSize.Small,
			text = props.text,
			variant = ButtonVariant.Subtle,
		}),
	})
end

return MenuButton