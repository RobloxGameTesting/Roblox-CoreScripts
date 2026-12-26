local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local LocalizationStrings = require(BuildExperience.LocalizationStrings)

local Button = Foundation.Button
local Text = Foundation.Text
local View = Foundation.View

local ButtonVariant = Foundation.Enums.ButtonVariant
local InputSize = Foundation.Enums.InputSize

local function AdCampaignIsActiveCard(props)
	local variant = props.variant or "active"
	local flag = props.campaignStartDate ~= nil
		and props.campaignStartDate ~= ""
		and props.campaignEndDate ~= nil
		and props.campaignEndDate ~= ""
	local title
	if variant == "complete" then
		title = LocalizationStrings.AD_CAMPAIGN_CARD_TITLE_COMPLETE
	else
		title = LocalizationStrings.AD_CAMPAIGN_CARD_TITLE_ACTIVE
	end
	local v
	if variant == "complete" then
		v = LocalizationStrings.AD_CAMPAIGN_CARD_DESC_COMPLETE
	else
		v = LocalizationStrings.AD_CAMPAIGN_CARD_ACTIVE_DESC
	end
	local localization = useLocalization({
		title = title,
		description = {
			v,
			startDate = props.campaignStartDate or "",
			endDate = props.campaignEndDate or "",
		},
		view = LocalizationStrings.AD_CAMPAIGN_CARD_VIEW,
	})

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "col gap-large size-full-0 auto-y padding-large stroke-standard stroke-default radius-large bg-surface-0",
		testId = "AdCampaignIsActiveCard",
	}, {
		Content = React.createElement(
			View,
			{ LayoutOrder = 1, tag = "col gap-xxsmall size-full-0 auto-y" },
			{
				Title = React.createElement(Text, {
					LayoutOrder = 1,
					Text = localization.title,
					tag = "size-full-0 auto-y text-title-medium text-wrap text-align-x-left content-emphasis",
				}),
				Description = if variant == "complete" or flag
					then React.createElement(Text, {
						LayoutOrder = 2,
						Text = localization.description,
						tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-left content-emphasis",
						testId = "AdCampaignIsActiveCard.Schedule",
					})
					else nil,
			}
		),

		Action = React.createElement(Button, {
			LayoutOrder = 2,
			text = localization.view,
			size = InputSize.Small,
			variant = ButtonVariant.Standard,
			width = UDim.new(1, 0),
			isDisabled = props.isDisabled == true,
			onActivated = props.onActivated,
			testId = "AdCampaignIsActiveCard.Action",
		}),
	})
end

return AdCampaignIsActiveCard