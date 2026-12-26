local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local LocalizationStrings = require(BuildExperience.LocalizationStrings)

local Button = Foundation.Button
local Icon = Foundation.Icon
local Text = Foundation.Text
local View = Foundation.View

local ButtonVariant = Foundation.Enums.ButtonVariant
local FillBehavior = Foundation.Enums.FillBehavior
local IconName = Foundation.Enums.IconName
local InputSize = Foundation.Enums.InputSize

local function SuggestedContentRatingCardView(props)
	local localization = useLocalization({
		accept = LocalizationStrings.PUBLISH_SUGGESTED_RATING_ACCEPT,
		body = LocalizationStrings.PUBLISH_SUGGESTED_RATING_BODY,
		title = { LocalizationStrings.PUBLISH_SUGGESTED_RATING_TITLE, displayName = props.displayName },
	})
	local tokens = Foundation.Hooks.useTokens()

	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		tag = "col gap-large size-full-0 auto-y padding-large stroke-standard stroke-default radius-large",
		testId = "SuggestedContentRatingCard",
	}, {
		Content = React.createElement(
			View,
			{ LayoutOrder = 1, tag = "col gap-xxsmall size-full-0 auto-y" },
			{
				Title = React.createElement(
					View,
					{ LayoutOrder = 1, tag = "row align-y-center gap-small size-full-0 auto-y" },
					{
						Icon = React.createElement(Icon, {
							LayoutOrder = 1,
							name = IconName.Megaphone,
							style = tokens.Color.Content.Emphasis,
						}),
						Label = React.createElement(Text, {
							LayoutOrder = 2,
							Text = localization.title,
							tag = "fill auto-y text-title-medium text-wrap text-align-x-left content-emphasis",
						}),
					}
				),
				Body = React.createElement(Text, {
					LayoutOrder = 2,
					Text = localization.body,
					tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-left content-emphasis",
				}),
			}
		),
		Actions = React.createElement(
			View,
			{ LayoutOrder = 2, tag = "row size-full-0 auto-y" },
			{
				Accept = React.createElement(Button, {
					text = localization.accept,
					size = InputSize.Small,
					variant = ButtonVariant.SoftEmphasis,
					fillBehavior = FillBehavior.Fill,
					isLoading = props.isAccepting,
					onActivated = props.onAccept,
					testId = "SuggestedContentRatingCard.Accept",
				}),
			}
		),
	})
end

return SuggestedContentRatingCardView