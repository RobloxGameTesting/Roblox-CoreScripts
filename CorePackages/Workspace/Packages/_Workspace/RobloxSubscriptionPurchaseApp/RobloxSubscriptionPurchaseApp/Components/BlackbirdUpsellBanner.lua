local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")
local parent = RobloxSubscriptionPurchaseApp.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local View = Foundation.View
local Text = Foundation.Text
local Icon = Foundation.Icon
local IconSize = Foundation.Enums.IconSize
local IconName = Foundation.Enums.IconName
local useTokens = Foundation.Hooks.useTokens

local useLocalization = require(parent.Localization).Hooks.useLocalization

local FFlagSupportNewBadgeRobloxPlus = require(RobloxSubscriptionPurchaseApp.Flags.FFlagSupportNewBadgeRobloxPlus)
local useRobloxPlusUpsellBannerNewBadgeInteraction = require(RobloxSubscriptionPurchaseApp.Hooks.useRobloxPlusUpsellBannerNewBadgeInteraction)
local RobloxPlusUpsellBannerCTA = require(script.Parent.RobloxPlusUpsellBannerCTA)
local FFlagRobloxPlusUpsellBannerUseTryItForFree = require(RobloxSubscriptionPurchaseApp.Flags.FFlagRobloxPlusUpsellBannerUseTryItForFree)
local defineFastFlag = game:DefineFastFlag("BoldBlackbirdUpsellBannerStroke", false)

local FFlagLuaAppsEnablePromptVIPServerPurchase = require(parent.SharedFlags).FFlagLuaAppsEnablePromptVIPServerPurchase
local FFlagTTOnboardingSheet = require(RobloxSubscriptionPurchaseApp.Flags.FFlagTTOnboardingSheet)
local FFlagAXPlusBannerItemDetailsPolish = require(parent.AvatarExperienceFlags).FFlagAXPlusBannerItemDetailsPolish

local function BlackbirdUpsellBanner(props)
	local tokens = useTokens()

	local localization = useLocalization({
		bannerText = {
			"Feature.RobloxSubscription.Label.BlackbirdUpsellBanner",
			discountPercentage = props.productInfo.initialDiscountPercentage or 10,
		},
		getFreeTrialText = FFlagRobloxPlusUpsellBannerUseTryItForFree
			and "Feature.RobloxSubscription.Action.TryItForFree"
			or "Feature.RobloxSubscription.Label.FreeTrialText",
		subscribe = "Feature.RobloxSubscription.Action.Subscribe",
	})

	local callback = React.useCallback(function()
		if props.productInfo.isFreeTrial then
			return localization.getFreeTrialText
		end
		return localization.subscribe
	end, { props.productInfo.isFreeTrial, localization.getFreeTrialText, localization.subscribe })

	local robloxPlusUpsellBannerNewBadgeInteraction
	if FFlagSupportNewBadgeRobloxPlus then
		robloxPlusUpsellBannerNewBadgeInteraction = useRobloxPlusUpsellBannerNewBadgeInteraction(props.onActivated)
	end
	if FFlagSupportNewBadgeRobloxPlus and FFlagAXPlusBannerItemDetailsPolish and props.hideNewBadge then
		robloxPlusUpsellBannerNewBadgeInteraction = {
			shouldShowNewBadge = false,
			onActivated = props.onActivated,
		}
	end

	return React.createElement(View, {
		tag = "size-full-0 auto-y padding-medium",
		onActivated = if FFlagSupportNewBadgeRobloxPlus
			then robloxPlusUpsellBannerNewBadgeInteraction.onActivated
			else props.onActivated,
		LayoutOrder = props.LayoutOrder,
	}, {
		ContentContainer = React.createElement(
			View,
			{ tag = "row align-y-center gap-small size-full-0 auto-y" },
			{
				BlackbirdIcon = React.createElement(Icon, {
					style = tokens.Color.Content.Emphasis,
					name = IconName.RobloxPlus,
					size = IconSize.Medium,
					LayoutOrder = 1,
				}),
				BannerText = React.createElement(Text, {
					Size = UDim2.new(0.7, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					TextWrapped = true,
					tag = "text-body-small text-align-x-left content-emphasis",
					Text = if (FFlagLuaAppsEnablePromptVIPServerPurchase or FFlagTTOnboardingSheet) and props.bannerText
						then props.bannerText
						else localization.bannerText,
					LayoutOrder = 2,
				}),
			}
		),
		SubscribeText = if not FFlagSupportNewBadgeRobloxPlus
			then React.createElement(Text, {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, 0, 0.5, 0),
				tag = "auto-xy text-body-small content-default",
				Text = "<u>" .. callback() .. "</u>",
				RichText = true,
			})
			else nil,

		SubscribeCTA = if FFlagSupportNewBadgeRobloxPlus
			then React.createElement(RobloxPlusUpsellBannerCTA, {
				productInfo = props.productInfo,
				shouldShowNewBadge = robloxPlusUpsellBannerNewBadgeInteraction.shouldShowNewBadge,
				ctaText = if FFlagTTOnboardingSheet then props.ctaText else nil,
			})
			else nil,

		UIStroke = React.createElement("UIStroke", {
			Color = tokens.Color.Stroke.Default.Color3,
			Transparency = tokens.Color.Stroke.Default.Transparency,
			Thickness = if defineFastFlag then tokens.Stroke.Thick else tokens.Stroke.Standard,
		}),
		UICorner = React.createElement("UICorner", {
			CornerRadius = UDim.new(0, tokens.Radius.Medium),
		}),
	})
end

return BlackbirdUpsellBanner