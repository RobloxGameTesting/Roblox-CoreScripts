local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local ButtonVariant = Foundation.Enums.ButtonVariant

local FFlagAXAvatarWorkshopPinning = require(AvatarWorkshop.Flags.FFlagAXAvatarWorkshopPinning)

local function ActionBar(props)
	local tokens = useTokens()

	local len = #props.actions

	local v = if len > 0 then tokens.Gap.Small * (len - 1) / len else 0

	local children = {}
	for layoutOrder, action in props.actions do
		children[action.key] = React.createElement(Foundation.View, {
			tag = "row auto-y",
			Size = UDim2.new(1 / len, -v, 0, 0),
			LayoutOrder = layoutOrder,
		}, {
			Button = React.createElement(Foundation.Button, {
				text = action.text,
				onActivated = action.onActivated,
				variant = action.variant,
				size = Foundation.Enums.ButtonSize.Medium,
				fillBehavior = Foundation.Enums.FillBehavior.Fill,
				testId = action.testId,
			}),
		})
	end

	if not FFlagAXAvatarWorkshopPinning or props.trailing == nil then
		return React.createElement(
			Foundation.View,
			{ tag = "row gap-small size-full-0 auto-y" },
			children
		)
	end

	return React.createElement(
		Foundation.View,
		{ tag = "row gap-small size-full-0 auto-y" },
		{
			Actions = React.createElement(
				Foundation.View,
				{ tag = "row fill gap-small auto-y", LayoutOrder = 1 },
				children
			),
			Trailing = React.createElement(
				Foundation.View,
				{ tag = "auto-xy", LayoutOrder = 2 },
				props.trailing
			),
		}
	)
end

return ActionBar