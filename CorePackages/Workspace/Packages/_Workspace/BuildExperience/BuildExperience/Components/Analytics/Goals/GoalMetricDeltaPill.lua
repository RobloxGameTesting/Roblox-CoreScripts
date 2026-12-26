local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)

local Icon = Foundation.Icon
local Text = Foundation.Text
local View = Foundation.View

local useTokens = Foundation.Hooks.useTokens
local IconName = Foundation.Enums.IconName
local IconPosition = Foundation.Enums.IconPosition
local IconSize = Foundation.Enums.IconSize
local IconVariant = Foundation.Enums.IconVariant

local function GoalMetricDeltaPill(props)
	local tokens = useTokens()
	local testId = props.testId or "GoalMetricDeltaPill"

	local style = if props.isPositive then tokens.Color.System.Success else tokens.Color.Content.Default
	local name = if props.isPositive then IconName.ArrowWideShortUp else IconName.ArrowWideShortDown
	local isLeft = (props.iconPosition or IconPosition.Left) == IconPosition.Left
	local backgroundStyle
	if props.isPositive then
		backgroundStyle = {
			Color3 = tokens.Color.System.Success.Color3,
			Transparency = tokens.Color.Shift.Shift_300.Transparency,
		}
	end

	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		tag = {
			["row align-y-center gap-xxsmall auto-xy padding-y-xxsmall padding-left-xsmall padding-right-small radius-small"] = true,
			["bg-shift-200"] = not props.isPositive,
		},
		backgroundStyle = backgroundStyle,
		testId = testId,
	}, {
		Arrow = React.createElement(Icon, {
			LayoutOrder = 1,
			name = name,
			size = IconSize.XSmall,
			variant = IconVariant.Filled,
			style = style,
		}),
		Icon = if props.icon
			then React.createElement(Icon, {
				LayoutOrder = if isLeft then 2 else 3,
				name = props.icon,
				size = IconSize.XSmall,
				tag = "content-default",
				testId = `{testId}-icon`,
			})
			else nil,

		Value = React.createElement(Text, {
			LayoutOrder = if isLeft then 3 else 2,
			Text = props.text,
			tag = "auto-xy text-caption-small text-align-x-left content-default",
		}),
	})
end

return GoalMetricDeltaPill