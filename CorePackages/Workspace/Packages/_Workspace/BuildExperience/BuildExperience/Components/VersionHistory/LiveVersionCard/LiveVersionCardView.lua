local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local Button = Foundation.Button
local Icon = Foundation.Icon
local Skeleton = Foundation.Skeleton
local Text = Foundation.Text
local View = Foundation.View

local ButtonVariant = Foundation.Enums.ButtonVariant
local FillBehavior = Foundation.Enums.FillBehavior
local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local InputSize = Foundation.Enums.InputSize
local Radius = Foundation.Enums.Radius
local useTokens = Foundation.Hooks.useTokens

local function MetricItem(props)
	local tokens = useTokens()

	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		tag = "row align-y-center gap-xxsmall auto-xy",
		testId = props.testId,
	}, {
		Icon = React.createElement(Icon, {
			LayoutOrder = 1,
			name = props.iconName,
			size = IconSize.XSmall,
			tag = "content-action-standard",
		}),
		Value = if props.value ~= nil
			then React.createElement(Text, {
				LayoutOrder = 2,
				Text = props.value,
				tag = "auto-xy text-caption-medium content-action-standard",
			})
			elseif props.isLoading then React.createElement(Skeleton, {
				LayoutOrder = 2,

				Size = UDim2.fromOffset(tokens.Size.Size_200, tokens.Size.Size_300),
				radius = Radius.Small,
				testId = `{props.testId}-skeleton`,
			})
			else nil,
	})
end

local function LiveVersionCardView(props)
	local testId = props.testId or "LiveVersionCardView"
	local hasTotalUpVotes = props.totalUpVotes ~= nil
		or props.totalVisits ~= nil
		or props.isTotalUpVotesLoading
		or props.isTotalVisitsLoading

	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		tag = "col gap-large size-full-0 auto-y padding-x-large padding-bottom-large padding-top-medium radius-large clip bg-shift-200",
		testId = testId,
	}, {
		Content = React.createElement(View, {
			LayoutOrder = 1,
			tag = "col gap-xxsmall size-full-0 auto-y",
			testId = `{testId}-content`,
		}, {
			Eyebrow = React.createElement(View, {
				LayoutOrder = 1,
				tag = "row align-x-left align-y-top gap-small size-full-0 auto-y",
				testId = `{testId}-eyebrow`,
			}, {
				VersionAndTitle = React.createElement(
					View,
					{ LayoutOrder = 1, tag = "col align-x-left align-y-top fill gap-xxsmall auto-y" },
					{
						Version = React.createElement(Text, {
							LayoutOrder = 1,
							Text = props.versionLabel,
							tag = "size-full-0 auto-y text-caption-medium text-align-x-left content-muted",
							testId = `{testId}-version`,
						}),
						Title = React.createElement(Text, {
							LayoutOrder = 2,
							Text = props.title,
							tag = "size-full-0 auto-y text-title-medium text-wrap text-align-x-left content-emphasis",
							testId = `{testId}-title`,
						}),
					}
				),
				Metrics = if hasTotalUpVotes
					then React.createElement(View, {
						LayoutOrder = 2,
						tag = "row align-y-center gap-small auto-xy padding-x-small padding-y-xsmall radius-small bg-action-standard",
						testId = `{testId}-metrics`,
					}, {
						TotalVisits = if props.totalVisits ~= nil or props.isTotalVisitsLoading
							then React.createElement(MetricItem, {
								layoutOrder = 1,
								iconName = IconName.Eye,
								value = props.totalVisits,
								isLoading = props.isTotalVisitsLoading,
								testId = `{testId}-total-visits`,
							})
							else nil,

						TotalUpVotes = if props.totalUpVotes ~= nil or props.isTotalUpVotesLoading
							then React.createElement(MetricItem, {
								layoutOrder = 2,
								iconName = IconName.ThumbUp,
								value = props.totalUpVotes,
								isLoading = props.isTotalUpVotesLoading,
								testId = `{testId}-total-up-votes`,
							})
							else nil,
					})
					else nil,
			}),

			Description = React.createElement(Text, {
				LayoutOrder = 2,
				Text = props.description,
				tag = "size-full-0 auto-y text-body-small text-wrap text-align-x-left content-emphasis",
				testId = `{testId}-description`,
			}),
		}),
		Actions = React.createElement(View, {
			LayoutOrder = 2,
			tag = "row size-full-0 auto-y",
			testId = `{testId}-actions`,
		}, {
			Play = React.createElement(Button, {
				text = props.playText,
				icon = IconName.PlaySmall,
				size = InputSize.Small,
				variant = ButtonVariant.SoftEmphasis,
				fillBehavior = FillBehavior.Fill,
				isDisabled = props.isPlayDisabled,
				onActivated = props.onPlayActivated,
				testId = `{testId}-play`,
			}),
		}),
	})
end

return LiveVersionCardView