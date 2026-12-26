local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)

local Icon = Foundation.Icon
local Skeleton = Foundation.Skeleton
local Text = Foundation.Text
local View = Foundation.View

local useTokens = Foundation.Hooks.useTokens
local IconName = Foundation.Enums.IconName
local IconPosition = Foundation.Enums.IconPosition
local IconSize = Foundation.Enums.IconSize
local IconVariant = Foundation.Enums.IconVariant
local Radius = Foundation.Enums.Radius

local function StatsCardView(props)
	local tokens = useTokens()
	local testId = props.testId or "StatsCardView"

	local style = if props.isDeltaPositive then tokens.Color.System.Success else tokens.Color.Content.Default
	local name = if props.isDeltaPositive then IconName.ArrowWideShortUp else IconName.ArrowWideShortDown

	local isLeft = (props.statIconPosition or IconPosition.Left) == IconPosition.Left
	local isLeft2 = (props.deltaIconPosition or IconPosition.Left) == IconPosition.Left

	local backgroundStyle
	if props.isDeltaPositive then
		backgroundStyle = {
			Color3 = tokens.Color.System.Success.Color3,
			Transparency = tokens.Color.Shift.Shift_300.Transparency,
		}
	end

	local isSelected = props.isSelected == true
	local createElement = React.createElement
	local props2 = {
		LayoutOrder = props.layoutOrder,
		tag = {
			["col gap-xsmall size-full-0 auto-y padding-large stroke-standard radius-large clip"] = true,

			["stroke-emphasis bg-surface-100"] = isSelected,
			["stroke-default"] = not isSelected,
		},
		testId = testId,
		onActivated = props.onActivated,
	}
	local header = React.createElement(
		View,
		{ LayoutOrder = 1, tag = "row size-full-0 auto-y" },
		{
			Title = React.createElement(Text, {
				Text = props.title,
				tag = "size-full-0 auto-y text-body-medium text-align-x-left text-truncate-end content-default",
				testId = `{testId}-title`,
			}),
		}
	)
	local reactCreateElement = React.createElement

	local props3 = { LayoutOrder = 2, tag = "row align-y-center gap-small size-full-0 auto-y" }

	local children

	if props.isLoading then
		children = {
			Loading = React.createElement(Skeleton, {
				LayoutOrder = 1,
				Size = UDim2.new(1, 0, 0, tokens.Size.Size_500),
				radius = Radius.Small,
				testId = `{testId}-loading`,
			}),
		}
	else
		children = {
			Stat = React.createElement(
				View,
				{ LayoutOrder = 1, tag = "row align-y-center gap-xsmall auto-xy" },
				{
					Icon = if props.statIcon
						then React.createElement(Icon, {
							LayoutOrder = if isLeft then 1 else 2,

							name = props.statIcon,
							size = IconSize.Small,
							tag = "content-emphasis",
							testId = `{testId}-stat-icon`,
						})
						else nil,

					Value = React.createElement(Text, {
						LayoutOrder = if isLeft then 2 else 1,
						Text = props.statText,
						tag = "auto-xy text-heading-small text-align-x-left content-emphasis",
						testId = `{testId}-stat`,
					}),
				}
			),
			Delta = if props.deltaText ~= nil
				then React.createElement(View, {
					LayoutOrder = 2,
					tag = {
						["row align-y-center gap-xxsmall auto-xy padding-y-xxsmall padding-left-xsmall padding-right-small radius-small"] = true,

						["bg-shift-200"] = not props.isDeltaPositive,
					},
					backgroundStyle = backgroundStyle,
					testId = `{testId}-delta`,
				}, {
					Arrow = React.createElement(Icon, {
						LayoutOrder = 1,
						name = name,
						size = IconSize.XSmall,
						variant = IconVariant.Filled,
						style = style,
					}),
					Icon = if props.deltaIcon
						then React.createElement(Icon, {
							LayoutOrder = if isLeft2 then 2 else 3,

							name = props.deltaIcon,
							size = IconSize.XSmall,
							tag = "content-default",
							testId = `{testId}-delta-icon`,
						})
						else nil,

					Value = React.createElement(Text, {
						LayoutOrder = if isLeft2 then 3 else 2,
						Text = props.deltaText,
						tag = "auto-xy text-caption-small text-align-x-left content-default",
					}),
				})
				else nil,
		}
	end

	local children2 = {
		Header = header,
		StatRow = reactCreateElement(View, props3, children),
	}
	return createElement(View, props2, children2)
end

return StatsCardView