local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local FFlagBuildAgentAdCampaignCard = require(BuildExperience.Flags.FFlagBuildAgentAdCampaignCard)

local FFlagBuildAgentAdCampaignRefreshEligibility = require(BuildExperience.Flags.FFlagBuildAgentAdCampaignRefreshEligibility)
local FFlagBuildCheckGamePermissions = require(BuildExperience.Flags.FFlagBuildCheckGamePermissions)
local ChatCardPriority = require(BuildExperience.Components.Chat.ChatCardEmphasis.ChatCardPriority)
local useChatCardEmphasis = require(BuildExperience.Components.Chat.ChatCardEmphasis.useChatCardEmphasis)

local Button = Foundation.Button
local Icon = Foundation.Icon
local Text = Foundation.Text
local View = Foundation.View

local ButtonVariant = Foundation.Enums.ButtonVariant
local FillBehavior = Foundation.Enums.FillBehavior
local IconName = Foundation.Enums.IconName
local InputSize = Foundation.Enums.InputSize

local function AdUpsellCard(props)
	local tokens = Foundation.Hooks.useTokens()

	local localization = useLocalization({
		title = LocalizationStrings.AD_UPSELL_CARD_TITLE,
		description = LocalizationStrings.AD_UPSELL_CARD_DESC,
		freeTitle = if FFlagBuildAgentAdCampaignCard then LocalizationStrings.AD_UPSELL_FREE_TITLE else nil,
		freeTitlePlural = if FFlagBuildAgentAdCampaignCard
			then { LocalizationStrings.AD_UPSELL_FREE_TITLE_PLURAL, promotionCount = props.freePromotionsRemaining }
			else nil,

		freeDescription = if FFlagBuildAgentAdCampaignCard then LocalizationStrings.AD_UPSELL_FREE_DESC else nil,

		noFreeTitle = if FFlagBuildAgentAdCampaignCard then LocalizationStrings.AD_UPSELL_NO_FREE_TITLE else nil,

		noFreeDescription = if FFlagBuildAgentAdCampaignCard then LocalizationStrings.AD_UPSELL_NO_FREE_DESC else nil,

		create = LocalizationStrings.AD_UPSELL_CARD_CREATE,
		dontShowAgain = LocalizationStrings.AD_UPSELL_CARD_DONT_SHOW_AGAIN,
		eligibilityError = if FFlagBuildAgentAdCampaignRefreshEligibility
			then (if props.eligibilityError == "unavailable" then LocalizationStrings.AD_CAMPAIGN_SHEET_FORBIDDEN_ERROR else LocalizationStrings.AD_CAMPAIGN_SHEET_INTERNAL_ERROR)
			else nil,
	})

	local text = localization.title
	local description = localization.description
	if FFlagBuildAgentAdCampaignCard then
		if props.fundingType == "paid" then
			text = localization.noFreeTitle
			description = localization.noFreeDescription
		elseif props.freePromotionsRemaining == 1 then
			text = localization.freeTitle
			description = localization.freeDescription
		elseif props.freePromotionsRemaining > 0 then
			text = localization.freeTitlePlural
			description = localization.freeDescription
		else
			text = localization.noFreeTitle
			description = localization.noFreeDescription
		end
	end
	local create = localization.create
	local dontShowAgain = localization.dontShowAgain
	local chatCardEmphasis = useChatCardEmphasis(ChatCardPriority.AdUpsell, props.emphasisOrder)

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		ref = props.containerRef,
		tag = "col gap-large size-full-0 auto-y padding-large stroke-standard stroke-default radius-large",
		testId = "AdUpsellCard",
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
							testId = "AdUpsellCard.Icon",
						}),
						Label = React.createElement(Text, {
							LayoutOrder = 2,
							Text = text,
							tag = "fill auto-y text-title-medium text-wrap text-align-x-left content-emphasis",
						}),
					}
				),
				Description = React.createElement(Text, {
					LayoutOrder = 2,
					Text = description,
					tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-left content-emphasis",
				}),
				EligibilityError = if FFlagBuildAgentAdCampaignRefreshEligibility and props.eligibilityError ~= nil
					then React.createElement(Text, {
						LayoutOrder = 3,
						Text = localization.eligibilityError,
						tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-left content-alert",
						testId = "AdUpsellCard.EligibilityError",
					})
					else nil,
			}
		),

		Actions = React.createElement(
			View,
			{ LayoutOrder = 2, tag = "row gap-small size-full-0 auto-y" },
			{
				Create = React.createElement(Button, {
					LayoutOrder = 1,
					text = create,
					size = InputSize.Small,
					variant = if chatCardEmphasis == true then ButtonVariant.Emphasis else ButtonVariant.SoftEmphasis,

					fillBehavior = FillBehavior.Fill,
					width = UDim.new(1, 0),
					isLoading = props.isCreatePending == true,
					isDisabled = (FFlagBuildAgentAdCampaignCard or FFlagBuildCheckGamePermissions)
						and props.isCreateDisabled == true,
					onActivated = props.onCreate,
					testId = "AdUpsellCard.Create",
				}),
				DontShowAgain = if not FFlagBuildAgentAdCampaignCard or props.onDismiss ~= nil
					then React.createElement(Button, {
						LayoutOrder = 2,
						text = dontShowAgain,
						size = InputSize.Small,
						variant = ButtonVariant.Standard,
						fillBehavior = FillBehavior.Fill,
						width = UDim.new(1, 0),
						onActivated = props.onDismiss,
						testId = "AdUpsellCard.DontShowAgain",
					})
					else nil,
			}
		),
	})
end

return AdUpsellCard