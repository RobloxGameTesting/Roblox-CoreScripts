local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local FFlagBuildAnalyticsFunnelTrackingCTA = require(BuildExperience.Flags.FFlagBuildAnalyticsFunnelTrackingCTA)

local GoalMetricDeltaPill = require(script.Parent.GoalMetricDeltaPill)

local Icon = Foundation.Icon
local Button = Foundation.Button
local Skeleton = Foundation.Skeleton
local Text = Foundation.Text
local View = Foundation.View
local IconSize = Foundation.Enums.IconSize
local Radius = Foundation.Enums.Radius
local useTokens = Foundation.Hooks.useTokens

local function GoalMetricRowView(props)
	local tokens = useTokens()
	local testId = props.testId or "GoalMetricRowView"

	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		tag = "col gap-xsmall size-full-0 auto-y",
		testId = testId,
	}, {
		Title = React.createElement(Text, {
			LayoutOrder = 1,
			Text = props.title,
			tag = "size-full-0 auto-y text-body-medium text-align-x-left text-truncate-end content-default",
			testId = `{testId}-title`,
		}),
		Value = if props.isLoading
			then React.createElement(Skeleton, {
				LayoutOrder = 2,
				Size = UDim2.new(1, 0, 0, tokens.Size.Size_500),
				radius = Radius.Small,
				testId = `{testId}-loading`,
			})
			elseif FFlagBuildAnalyticsFunnelTrackingCTA and props.emptyStateAction ~= nil
			then React.createElement(Button, {
				LayoutOrder = 2,
				text = props.emptyStateAction.text,
				onActivated = props.emptyStateAction.onActivated,
				size = Foundation.Enums.InputSize.Small,
				variant = Foundation.Enums.ButtonVariant.SoftEmphasis,
				fillBehavior = Foundation.Enums.FillBehavior.Fill,
				width = UDim.new(1, 0),
				testId = `{testId}-empty-action`,
			})
			else React.createElement(
				View,
				{ LayoutOrder = 2, tag = "row align-y-center gap-small size-full-0 auto-y" },
				{
					Icon = if props.icon
						then React.createElement(Icon, {
							LayoutOrder = 1,
							name = props.icon,
							size = IconSize.Medium,
							tag = "content-emphasis",
							testId = `{testId}-icon`,
						})
						else nil,

					Value = React.createElement(Text, {
						LayoutOrder = 2,
						Text = props.valueText,
						tag = "auto-xy text-heading-small text-align-x-left content-emphasis",
						testId = `{testId}-value`,
					}),
					Delta = if props.deltaText ~= nil
						then React.createElement(GoalMetricDeltaPill, {
							layoutOrder = 3,
							text = props.deltaText,
							isPositive = props.isDeltaPositive == true,
							testId = `{testId}-delta`,
						})
						else nil,
				}
			),
	})
end

return GoalMetricRowView