local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)

local Icon = Foundation.Icon
local Skeleton = Foundation.Skeleton
local Text = Foundation.Text
local View = Foundation.View
local IconSize = Foundation.Enums.IconSize
local Radius = Foundation.Enums.Radius
local useTokens = Foundation.Hooks.useTokens

local function InstantStatCard(props)
	local tokens = useTokens()
	local testId = props.testId or "InstantStatCard"
	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		tag = "col gap-none size-full-0 auto-y",
		testId = testId,
	}, {
		Label = React.createElement(Text, {
			LayoutOrder = 1,
			Text = props.label,
			tag = "size-full-0 auto-y text-body-medium text-align-x-left text-truncate-end content-default",
			testId = `{testId}-label`,
		}),
		Value = React.createElement(
			View,
			{ LayoutOrder = 2, tag = "row align-y-center gap-xsmall auto-xy padding-y-xxsmall" },
			{
				Icon = React.createElement(Icon, {
					LayoutOrder = 1,
					name = props.icon,
					size = IconSize.Large,
					tag = "content-emphasis",
					testId = `{testId}-icon`,
				}),
				Number = if props.isLoading
					then React.createElement(Skeleton, {
						LayoutOrder = 2,
						Size = UDim2.fromOffset(tokens.Size.Size_1000, tokens.Size.Size_500),
						radius = Radius.Small,
						testId = `{testId}-loading`,
					})
					else React.createElement(Text, {
						LayoutOrder = 2,
						Text = props.valueText,
						tag = "auto-xy text-heading-small text-align-x-left content-emphasis",
						testId = `{testId}-value`,
					}),
			}
		),
	})
end

return InstantStatCard