local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)

local RobloxSubscriptionPurchaseApp = require(parent.RobloxSubscriptionPurchaseApp)
local BlackbirdUpsellBanner = RobloxSubscriptionPurchaseApp.Components.BlackbirdUpsellBanner

local Foundation = require(parent.Foundation)
local ButtonVariant = Foundation.Enums.ButtonVariant
local Dialog = Foundation.Dialog
local Checkbox = Foundation.Checkbox
local View = Foundation.View
local DialogSize = Foundation.Enums.DialogSize

local ProductDetailsContainer = require(Package.Generic.ProductDetailsContainer)
local CartPricingProductDetails = require(script.Parent.CartPricingProductDetails)
local buildCartPricingOfferCheckboxes = require(script.Parent.buildCartPricingOfferCheckboxes)
local useCartPricing = require(script.Parent.useCartPricing)

local useFocusNavigationRefs = require(Package.Generic.Hooks.useFocusNavigationRefs)

local LocalizationService = game:GetService("LocalizationService")
local Localization = require(parent.AppLocales).Localization
local Localization2 = require(parent.Localization)
local LocalizationProvider = Localization2.LocalizationProvider
local useLocalization = Localization2.Hooks.useLocalization

local UrlBuilder = require(parent.UrlBuilder).UrlBuilder

local SubtitleComponentMap = require(script.Parent.SubtitleComponentMap)

local UnifiedProductPurchaseModalTypes = require(script.Parent.Parent.v3.UnifiedProductPurchaseModalTypes)
local UnifiedPurchaseModalTypeEnum = require(Package.Enums.UnifiedPurchaseModalTypeEnum)

local FFlagUnifiedPurchaseFlowMarketplaceUIImprovements = require(Package.Parent.SharedFlags).FFlagUnifiedPurchaseFlowMarketplaceUIImprovements
local FFlagUnifiedPurchaseAddSkeleton = require(Package.Parent.SharedFlags).FFlagUnifiedPurchaseAddSkeleton

local FFlagEnableUnifiedPurchaseFlowForDevSubs = require(Package.Parent.SharedFlags).FFlagEnableUnifiedPurchaseFlowForDevSubs

local FFlagOffersOnlyAffordableLock = require(Package.Parent.SharedFlags).FFlagOffersOnlyAffordableLock
local FFlagLuaAppAddTestIdsForArrow = require(Package.Parent.SharedFlags).FFlagLuaAppAddTestIdsForArrow

local cartPricingResponseLineItem = require(script.Parent.cartPricingResponseLineItem)

local function UnifiedProductPurchaseModalV2(props)
	local localization = useLocalization({
		Buy = "IAPExperience.PurchasePrompt.Action.Buy",
		Subscribe = "Feature.Subscription.Action.Subscribe",
		BuyItem = "IAPExperience.PurchasePrompt.Title.BuyItem",
		BuyItemV2 = FFlagUnifiedPurchaseFlowMarketplaceUIImprovements and "IAPExperience.PurchasePrompt.Title.BuyItemV2"
			or nil,
		GetSubscription = "IAPExperience.SubscriptionPurchasePrompt.Label.GetSubscription",
		BuyExperience = "IAPExperience.PurchasePrompt.Title.BuyExperience",
		BuyItems = "IAPExperience.PurchasePrompt.Title.BuyItems",

		BuyAvatar = FFlagUnifiedPurchaseFlowMarketplaceUIImprovements
			and "IAPExperience.PurchasePrompt.Header.BuyAvatar"
			or nil,
		TestPurchaseDisclaimer = "IAPExperience.PurchasePrompt.Text.TestPurchase",

		PerMonth = FFlagEnableUnifiedPurchaseFlowForDevSubs and "Feature.Subscription.Text.PerMonth" or nil,
		SubscribeTermsAgreement = if FFlagEnableUnifiedPurchaseFlowForDevSubs
			then {
				"Feature.Subscription.Footer.PurchasePromptLegalText",
				SubscribeButtonTitle = '"Subscribe"',
				tosUrl = UrlBuilder.static.about.terms(),
			}
			else nil,
	})

	local perMonth
	if
		FFlagEnableUnifiedPurchaseFlowForDevSubs
		and props.purchaseModalType == UnifiedPurchaseModalTypeEnum.DeveloperSubscription
	then
		perMonth = localization.PerMonth
	end

	local cartPricing = useCartPricing({
		product = props.product,
		purchaseModalType = props.purchaseModalType,
		cartPricingResponse = props.cartPricingResponse,
		onCartOfferAppliedChanged = props.onCartOfferAppliedChanged,
	})

	local postPurchaseActions, setPostPurchaseActions = React.useState(props.postPurchaseActions or {})

	local purchaseModalType = props.purchaseModalType

	local text
	if
		FFlagEnableUnifiedPurchaseFlowForDevSubs
		and purchaseModalType == UnifiedPurchaseModalTypeEnum.DeveloperSubscription
	then
		text = localization.GetSubscription
	elseif purchaseModalType == UnifiedPurchaseModalTypeEnum.MultiItem then
		text = localization.BuyAvatar
	elseif purchaseModalType == UnifiedPurchaseModalTypeEnum.Experience then
		text = localization.BuyExperience
	else
		text = localization.BuyItemV2
	end

	local ref, ref2 = useFocusNavigationRefs(props.buttons.cancelActivated, props.onBuyItemButtonMounted)

	local onActivated = React.useCallback(function()
		if postPurchaseActions and props.setPostPurchaseActions then
			props.setPostPurchaseActions(postPurchaseActions)
		end

		props.buttons.buyItemActivated()
	end, { props.buttons.buyItemActivated, postPurchaseActions })

	React.useEffect(function()
		setPostPurchaseActions(props.postPurchaseActions or {})
	end, { props.postPurchaseActions })

	local isDisabled = props.buttons.isDisabled
		or props.isCartPricingLoading == true
		or FFlagUnifiedPurchaseAddSkeleton and props.isLoading == true

	local priceWithoutOffersDiscounts = cartPricing.priceWithoutOffersDiscounts
	local priceAfterOffersDiscounts = cartPricing.priceAfterOffersDiscounts
	local flag = priceWithoutOffersDiscounts ~= nil and priceWithoutOffersDiscounts > props.robuxBalanceAmount
	local flag2 = priceAfterOffersDiscounts ~= nil and priceAfterOffersDiscounts <= props.robuxBalanceAmount

	local isDisabled2 = isDisabled or flag and (not FFlagOffersOnlyAffordableLock or flag2)

	local len = if cartPricing.showCartOfferUi then #cartPricing.cartPricingOffers else 0

	local children = React.useMemo(
		function()
			local children = {}
			for i, postPurchaseAction in postPurchaseActions do
				children[postPurchaseAction.actionKey] = React.createElement(Checkbox, {
					LayoutOrder = len + i,
					size = "XSmall",
					label = postPurchaseAction.label,
					isChecked = postPurchaseAction.isActionSelected,
					isDisabled = isDisabled,
					onActivated = function()
						setPostPurchaseActions(function(p)
							local clone = table.clone(p)
							clone[i] = {
								label = postPurchaseAction.label,
								isActionSelected = not postPurchaseAction.isActionSelected,
								actionKey = postPurchaseAction.actionKey,
							}
							return clone
						end)
					end,
				})
			end
			return children
		end,
		{
			postPurchaseActions,
			len,
			isDisabled,
		}
	)

	local subtitleView
	if props.subtitleView then
		local subtitleComponent = SubtitleComponentMap[props.subtitleView.componentName]
		if subtitleComponent then
			subtitleView = React.createElement(subtitleComponent, props.subtitleView.props)
		end
	end

	local productDetailsContainer = React.createElement(CartPricingProductDetails, {
		cartPricing = cartPricing,
		purchaseModalType = props.purchaseModalType,
		subtitleView = subtitleView,
		priceSuffix = perMonth,
		isLoading = props.isLoading,
		isCartPricingLoading = props.isCartPricingLoading,
	})

	local cartPricingOfferCheckboxes = buildCartPricingOfferCheckboxes({
		cartPricing = cartPricing,
		isDisabled = isDisabled2,
	})

	local clone = table.clone(cartPricingOfferCheckboxes)
	for k, child in pairs(children) do
		clone[k] = child
	end

	local postPurchaseActions2
	if next(cartPricingOfferCheckboxes) or next(children) then
		postPurchaseActions2 = React.createElement(
			View,
			{ tag = "col gap-medium auto-y size-full-0 align-x-start align-y-start", LayoutOrder = 1 },
			clone
		)
	end

	local text2
	if
		FFlagEnableUnifiedPurchaseFlowForDevSubs
		and props.purchaseModalType == UnifiedPurchaseModalTypeEnum.DeveloperSubscription
	then
		text2 = localization.Subscribe
	else
		text2 = localization.Buy
	end

	local actions = {
		{
			text = text2,
			variant = ButtonVariant.Emphasis,
			onActivated = onActivated,
			isDisabled = isDisabled,
			ref = ref2,
			inputDelay = if props.buttons.buyItemEnableInputDelayed and not props.buttons.isDisabled then 2.5 else 0,
		},
	}

	local subscribeTerms

	if
		FFlagEnableUnifiedPurchaseFlowForDevSubs
		and props.purchaseModalType == UnifiedPurchaseModalTypeEnum.DeveloperSubscription
	then
		local text3 = string.gsub(localization.SubscribeTermsAgreement or "", "<a.->(.-)</a>", "%1")
		text3 = string.gsub(text3, "<.->", "")
		subscribeTerms = React.createElement(Foundation.Text, {
			LayoutOrder = 6,
			Text = text3,
			tag = "wrap size-full-0 auto-y text-caption-small text-wrap text-align-x-left",
		})
	end

	return React.createElement(Dialog.Root, {
		size = DialogSize.Medium,
		onClose = props.buttons.cancelActivated,
		ref = ref,
		disablePortal = false,

		testId = FFlagLuaAppAddTestIdsForArrow and "--iap-product-purchase" or nil,
	}, {
		DialogTitle = React.createElement(Dialog.Title, { text = text }),
		DialogContent = React.createElement(
			View,
			{ tag = "col gap-medium auto-y size-full-0 align-x-center align-y-center", LayoutOrder = 1 },
			{ ProductDetailsContainer = productDetailsContainer }
		),
		ActionsSection = React.createElement(
			View,
			{ tag = "col size-full-0 auto-y gap-xlarge", LayoutOrder = 3 },
			{
				PostPurchaseActions = postPurchaseActions2,
				BuyAndUpsell = React.createElement(
					View,
					{ tag = "col size-full-0 auto-y gap-medium", LayoutOrder = 2 },
					{
						DialogActions = React.createElement(Dialog.Actions, {
							LayoutOrder = 1,
							orientation = Foundation.Enums.Orientation.Horizontal,
							actions = actions,
						}),
						BlackbirdUpsellBanner = if props.BlackbirdUpsellBannerProductInfo and props.onBlackbirdUpsellActivated
							then React.createElement(BlackbirdUpsellBanner, {
								productInfo = props.BlackbirdUpsellBannerProductInfo,
								onActivated = props.onBlackbirdUpsellActivated,
								LayoutOrder = 2,
							})
							else nil,
					}
				),
			}
		),

		TestDisclaimer = if props.isTestPurchase
			then React.createElement(Foundation.Text, {
				LayoutOrder = 5,
				Text = localization.TestPurchaseDisclaimer,
				tag = "auto-y size-full-0 text-caption-small text-align-x-center text-wrap wrap",
			})
			else nil,

		SubscribeTerms = subscribeTerms,
	})
end

local function UnifiedProductPurchaseModalV2Container(props)
	return React.createElement(
		LocalizationProvider,
		{
			localization = Localization.new(LocalizationService.RobloxLocaleId),
		},
		{
			ProductPurchaseModal = React.createElement(UnifiedProductPurchaseModalV2, props),
		}
	)
end

return UnifiedProductPurchaseModalV2Container