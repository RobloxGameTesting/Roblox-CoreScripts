local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local AdUpsellCard = require(BuildExperience.Components.Ads.AdUpsellCard)
local FFlagBuildAgentAdCampaignCard = require(BuildExperience.Flags.FFlagBuildAgentAdCampaignCard)
local FFlagBuildAdUpsellPinned = require(BuildExperience.Flags.FFlagBuildAdUpsellPinned)

local Text = Foundation.Text
local View = Foundation.View

local function AdUpsellMilestoneView(props)
	return React.createElement(View, {
		LayoutOrder = props.order,
		tag = {
			["size-full-0 auto-y"] = FFlagBuildAdUpsellPinned,
			["col gap-xxlarge size-full-0 auto-y"] = not FFlagBuildAdUpsellPinned,
		},
		testId = `AdUpsellMilestone.{props.order}`,
	}, {
		Congrats = if not FFlagBuildAdUpsellPinned
			then React.createElement(Text, {
				LayoutOrder = 1,
				Text = props.congratsText,
				tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-left content-emphasis",
				testId = `AdUpsellCongrats.{props.order}`,
			})
			else nil,

		Card = React.createElement(AdUpsellCard, {
			LayoutOrder = if FFlagBuildAdUpsellPinned then 1 else 2,
			containerRef = props.cardRef,
			isCreatePending = props.isCreatePending,
			freePromotionsRemaining = if FFlagBuildAgentAdCampaignCard then props.freePromotionsRemaining else nil,

			isCreateDisabled = props.isCreateDisabled == true,
			onCreate = props.onCreate,
			onDismiss = props.onDismiss,
			emphasisOrder = props.order,
		}),
	})
end

return AdUpsellMilestoneView