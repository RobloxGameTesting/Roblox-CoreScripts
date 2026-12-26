local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent

local React = require(parent2.React)
local Foundation = require(parent2.Foundation)

local Button = Foundation.Button
local Image = Foundation.Image
local Text = Foundation.Text
local View = Foundation.View
local ButtonVariant = Foundation.Enums.ButtonVariant
local FillBehavior = Foundation.Enums.FillBehavior
local InputSize = Foundation.Enums.InputSize

local function ToastWithIconAction(props)
	local flag = props.text ~= nil and props.text ~= ""

	return React.createElement(View, {
		Size = UDim2.new(props.width, UDim.new()),
		tag = "col gap-medium auto-y padding-medium radius-medium bg-over-media-0",
		testId = "--captures-toast-with-icon-action",
	}, {
		Header = React.createElement(
			View,
			{ LayoutOrder = 1, tag = "row gap-small size-full-0 auto-y" },
			{
				Media = React.createElement(Image, {
					LayoutOrder = 1,
					Image = props.icon,
					tag = "size-1200-1200",
				}),
				Content = React.createElement(
					View,
					{ LayoutOrder = 2, tag = "col fill self-center gap-xxsmall auto-y" },
					{
						Header = React.createElement(Text, {
							LayoutOrder = 1,
							Text = props.title,
							tag = "size-full-0 auto-y text-title-small text-align-x-left text-truncate-end content-emphasis",
						}),
						Body = if flag
							then React.createElement(Text, {
								LayoutOrder = 2,
								Text = props.text,
								tag = "size-full-0 auto-y text-body-small text-wrap text-align-x-left content-default",
							})
							else nil,
					}
				),
			}
		),

		Actions = React.createElement(
			View,
			{
				LayoutOrder = 2,
				tag = "row gap-small size-full-0 auto-y",
				testId = "--captures-toast-with-icon-action--actions",
			},
			{
				PrimaryAction = React.createElement(Button, {
					LayoutOrder = 1,
					text = props.actionText,
					onActivated = props.onAction,
					variant = ButtonVariant.Emphasis,
					size = InputSize.Medium,
					fillBehavior = FillBehavior.Fill,
					testId = "--captures-toast-with-icon-action--primary",
				}),
				IconAction = React.createElement(Button, {
					LayoutOrder = 2,
					icon = props.iconActionIcon,
					onActivated = props.onIconAction,
					variant = ButtonVariant.Standard,
					size = InputSize.Medium,
					testId = "--captures-toast-with-icon-action--icon",
				}),
			}
		),
	})
end

return ToastWithIconAction