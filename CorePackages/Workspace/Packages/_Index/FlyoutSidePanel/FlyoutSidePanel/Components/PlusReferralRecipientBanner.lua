local FlyoutSidePanel = script:FindFirstAncestor("FlyoutSidePanel")
local parent = FlyoutSidePanel.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local Text = Foundation.Text
local Icon = Foundation.Icon
local IconSize = Foundation.Enums.IconSize
local IconName = Foundation.Enums.IconName
local useLocalization = require(parent.Localization).Hooks.useLocalization
local FlyoutAnalytics = require(script.Parent.Parent.Analytics.FlyoutAnalytics)
local SharedFlags = require(parent.SharedFlags)
local FIntPlusReferralRewardRobux = SharedFlags.FIntPlusReferralRewardRobux
local usePlusReferralFlyoutNewBadge = require(FlyoutSidePanel.Hooks.usePlusReferralFlyoutNewBadge)

local function PlusReferralRecipientBanner(props)
	local tokens = useTokens()
	local localization = useLocalization({
		bannerText = {
			"Feature.RobloxSubscription.Heading.ReferralRecipientEntry",
			amount = tostring(FIntPlusReferralRewardRobux),
		},
		newBadgeText = "Feature.RobloxSubscription.Label.New",
	})

	local callback = React.useCallback(function()
		props.closeDrawer()
		if props.onOpenReferralSheet then
			props.onOpenReferralSheet(props.referrerId)
		end
		FlyoutAnalytics.onFlyoutContentItemClicked({
			integrationId = "PlusReferralRecipient",
			source = "click",
		})
	end, { props.closeDrawer, props.referrerId, props.onOpenReferralSheet })

	local plusReferralFlyoutNewBadge = usePlusReferralFlyoutNewBadge(callback, "RobloxPlusUpsellImpressionCount3")

	return React.createElement(Foundation.View, {
		tag = "row align-y-center gap-medium size-full-0 auto-y padding-x-medium padding-y-medium",
		onActivated = plusReferralFlyoutNewBadge.onActivated,
		testId = "--core-ui-flyout-plus-referral-recipient",
		LayoutOrder = props.layoutOrder,
	}, {
		PlusIcon = React.createElement(Icon, {
			style = tokens.Color.Content.Emphasis,
			name = IconName.RobloxPlus,
			size = IconSize.Medium,
			LayoutOrder = 1,
		}),
		BannerText = React.createElement(Text, {
			tag = "fill auto-y text-body-small text-wrap text-align-x-left content-emphasis",
			Text = localization.bannerText,
			LayoutOrder = 2,
		}),
		NewBadge = if plusReferralFlyoutNewBadge.shouldShowNewBadge
			then React.createElement(
				Foundation.View,
				{ tag = "auto-xy padding-x-xsmall padding-y-xxsmall radius-circle bg-system-contrast", LayoutOrder = 3 },
				{
					Text = React.createElement(Text, {
						Text = localization.newBadgeText,
						tag = "auto-xy text-title-small",
						textStyle = tokens.Color.Surface.Surface_0,
					}),
				}
			)
			else nil,
	})
end

return PlusReferralRecipientBanner