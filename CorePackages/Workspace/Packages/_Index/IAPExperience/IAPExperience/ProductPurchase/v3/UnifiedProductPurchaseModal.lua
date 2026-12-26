local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)

local Foundation = require(parent.Foundation)
local ButtonVariant = Foundation.Enums.ButtonVariant
local Checkbox = Foundation.Checkbox
local Sheet = Foundation.Sheet
local Button = Foundation.Button
local View = Foundation.View
local Text = Foundation.Text
local FillBehavior = Foundation.Enums.FillBehavior

local UnifiedProductDetails = require(Package.Generic.UnifiedProductDetails)
local PriceSummary = require(Package.Generic.PriceSummary)
local UnifiedPurchaseModalHeader = require(Package.Generic.UnifiedPurchaseModalHeader)
local ProductDetailsContainer = require(Package.Generic.ProductDetailsContainer)

local useCartPricing = require(Package.ProductPurchase.v4.useCartPricing)
local buildCartPricingOfferCheckboxes = require(Package.ProductPurchase.v4.buildCartPricingOfferCheckboxes)
local cartPricingResponseLineItem = require(Package.ProductPurchase.v4.cartPricingResponseLineItem)
local CartPricingProductDetails = require(Package.ProductPurchase.v4.CartPricingProductDetails)

local UrlBuilder = require(parent.UrlBuilder).UrlBuilder

local useInitialButtonDisableDelay = require(Package.Generic.Hooks.useInitialButtonDisableDelay)
local useFocusNavigationRefs = require(Package.Generic.Hooks.useFocusNavigationRefs)

local LocalizationService = game:GetService("LocalizationService")
local Localization = require(parent.AppLocales).Localization
local Localization2 = require(parent.Localization)
local LocalizationProvider = Localization2.LocalizationProvider
local useLocalization = Localization2.Hooks.useLocalization

local UnifiedProductPurchaseModalTypes = require(script.Parent.UnifiedProductPurchaseModalTypes)
local UnifiedPurchaseModalTypeEnum = require(Package.Enums.UnifiedPurchaseModalTypeEnum)

local FFlagEnableUnifiedPurchaseFlowForDevSubs = require(Package.Parent.SharedFlags).FFlagEnableUnifiedPurchaseFlowForDevSubs

local FFlagUnifiedPurchaseFlowMarketplaceUIImprovements = require(Package.Parent.SharedFlags).FFlagUnifiedPurchaseFlowMarketplaceUIImprovements
local FFlagOffersOnlyAffordableLock = require(Package.Parent.SharedFlags).FFlagOffersOnlyAffordableLock
local FFlagLuaAppAddTestIdsForArrow = require(Package.Parent.SharedFlags).FFlagLuaAppAddTestIdsForArrow

local FFlagLuaAppsEnablePromptVIPServerPurchase = require(Package.Parent.SharedFlags).FFlagLuaAppsEnablePromptVIPServerPurchase

local PricingTypes = require(Package.ProductPurchase.PricingTypes)

local RobloxSubscriptionPurchaseApp = require(parent.RobloxSubscriptionPurchaseApp)
local BlackbirdUpsellBanner = RobloxSubscriptionPurchaseApp.Components.BlackbirdUpsellBanner

local function UnifiedProductPurchaseModal(props)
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

		PerMonth = (FFlagEnableUnifiedPurchaseFlowForDevSubs or FFlagLuaAppsEnablePromptVIPServerPurchase)
			and "Feature.Subscription.Text.PerMonth"
			or nil,

		Free = FFlagLuaAppsEnablePromptVIPServerPurchase and "Feature.Catalog.LabelFree" or nil,
		FreeWithPlus = FFlagLuaAppsEnablePromptVIPServerPurchase and "Feature.PrivateServers.Action.FreeWithBlackbird"
			or nil,

		CreatePrivateServer = FFlagLuaAppsEnablePromptVIPServerPurchase
			and "Feature.PrivateServers.Action.CreatePrivateServer"
			or nil,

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
	elseif FFlagLuaAppsEnablePromptVIPServerPurchase and props.isMonthlyPrice then
		perMonth = localization.PerMonth
	end

	local postPurchaseActions, setPostPurchaseActions = React.useState(props.postPurchaseActions or {})
	local titleText, setTitleText = React.useState(localization.BuyItem)

	local initialButtonDisableDelay = useInitialButtonDisableDelay(props.buttons.isDisabled)

	local cartPricing = useCartPricing({
		product = props.product,
		purchaseModalType = props.purchaseModalType,
		cartPricingResponse = props.cartPricingResponse,
		onCartOfferAppliedChanged = props.onCartOfferAppliedChanged,
	})

	local isDisabled = props.buttons.isDisabled
		or props.isCartPricingLoading == true
		or initialButtonDisableDelay == true

	local priceWithoutOffersDiscounts = cartPricing.priceWithoutOffersDiscounts
	local priceAfterOffersDiscounts = cartPricing.priceAfterOffersDiscounts
	local flag = priceWithoutOffersDiscounts ~= nil and priceWithoutOffersDiscounts > props.robuxBalanceAmount
	local flag2 = priceAfterOffersDiscounts ~= nil and priceAfterOffersDiscounts <= props.robuxBalanceAmount

	local isDisabled2 = isDisabled or flag and (not FFlagOffersOnlyAffordableLock or flag2)

	local len = if cartPricing.showCartOfferUi then #cartPricing.cartPricingOffers else 0

	React.useEffect(function()
		local purchaseModalType = props.purchaseModalType

		if
			FFlagEnableUnifiedPurchaseFlowForDevSubs
			and purchaseModalType == UnifiedPurchaseModalTypeEnum.DeveloperSubscription
		then
			setTitleText(localization.GetSubscription)
		elseif purchaseModalType == UnifiedPurchaseModalTypeEnum.MultiItem then
			if FFlagUnifiedPurchaseFlowMarketplaceUIImprovements then
				setTitleText(localization.BuyAvatar)
			else
				setTitleText(localization.BuyItems)
			end
		elseif purchaseModalType == UnifiedPurchaseModalTypeEnum.Experience then
			setTitleText(localization.BuyExperience)
		elseif
			FFlagLuaAppsEnablePromptVIPServerPurchase
			and purchaseModalType == UnifiedPurchaseModalTypeEnum.VIPServer
		then
			setTitleText(localization.CreatePrivateServer)
		elseif FFlagUnifiedPurchaseFlowMarketplaceUIImprovements then
			setTitleText(localization.BuyItemV2)
		else
			setTitleText(localization.BuyItem)
		end
	end, { props.purchaseModalType })

	local focusNavigationRefs, ref = useFocusNavigationRefs(props.buttons.cancelActivated, props.onBuyItemButtonMounted)

	local onActivated = React.useCallback(function()
		if postPurchaseActions and props.setPostPurchaseActions then
			props.setPostPurchaseActions(postPurchaseActions)
		end

		props.buttons.buyItemActivated()
	end, { props.buttons.buyItemActivated, postPurchaseActions })

	React.useEffect(function()
		setPostPurchaseActions(props.postPurchaseActions or {})
	end, { props.postPurchaseActions })

	local text
	if
		FFlagEnableUnifiedPurchaseFlowForDevSubs
		and props.purchaseModalType == UnifiedPurchaseModalTypeEnum.DeveloperSubscription
	then
		text = localization.Subscribe
	else
		text = localization.Buy
	end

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
	local cartPricingOfferCheckboxes = buildCartPricingOfferCheckboxes({
		cartPricing = cartPricing,
		isDisabled = isDisabled2,
	})

	local clone = table.clone(cartPricingOfferCheckboxes)
	for k, child in pairs(children) do
		clone[k] = child
	end

	local postPurchaseActions2 = React.createElement(
		View,
		{ tag = "col gap-medium auto-y size-full-0 align-x-start align-y-start", LayoutOrder = 2 },
		clone
	)

	local itemPrice = props.product.itemPrice
	local v = if itemPrice then itemPrice.priceInRobux else props.product.itemRobuxCost

	local v2
	if FFlagLuaAppsEnablePromptVIPServerPurchase then
		if v ~= 0 then
			v2 = nil
		elseif props.isFreeWithRobloxPlus then
			v2 = localization.FreeWithPlus
		elseif props.isMonthlyPrice then
			v2 = localization.Free
		else
			v2 = nil
		end
	end

	local subscribeTerms

	if
		FFlagEnableUnifiedPurchaseFlowForDevSubs
		and props.purchaseModalType == UnifiedPurchaseModalTypeEnum.DeveloperSubscription
	then
		local text2 = string.gsub(localization.SubscribeTermsAgreement or "", "<a.->(.-)</a>", "%1")
		text2 = string.gsub(text2, "<.->", "")
		subscribeTerms = React.createElement(Text, {
			LayoutOrder = 4,
			Text = text2,
			tag = "wrap size-full-0 auto-y text-caption-small text-wrap text-align-x-left",
		})
	end

	local productDetailsContainer = React.createElement(CartPricingProductDetails, {
		cartPricing = cartPricing,
		purchaseModalType = props.purchaseModalType,
		priceSuffix = perMonth,
		priceText = if FFlagLuaAppsEnablePromptVIPServerPurchase then v2 else nil,
		includePriceSuffixOnOriginal = if FFlagLuaAppsEnablePromptVIPServerPurchase then props.isMonthlyPrice else nil,
		isCartPricingLoading = props.isCartPricingLoading,
	})

	return React.createElement(Sheet.Root, {
		onClose = props.buttons.cancelActivated,
		preferCenterSheet = true,
		ref = if initialButtonDisableDelay then nil else focusNavigationRefs,
	}, {
		Header = React.createElement(
			Sheet.Header,
			{
				hasCloseAffordance = if FFlagUnifiedPurchaseFlowMarketplaceUIImprovements
					then (if props.hideUserRobuxBalance then true else nil)
					else nil,
			},
			{
				ModalHeader = React.createElement(UnifiedPurchaseModalHeader, {
					titleText = titleText,
					robuxBalanceAmount = props.robuxBalanceAmount,
					hideUserRobuxBalance =
						if FFlagUnifiedPurchaseFlowMarketplaceUIImprovements then props.hideUserRobuxBalance else nil,

					titleTestId = FFlagLuaAppAddTestIdsForArrow and "--iap-product-purchase--title" or nil,
				}),
			}
		),
		Content = React.createElement(
			Sheet.Content,
			{ LayoutOrder = 2 },
			{
				SheetContentContainer = React.createElement(
					View,
					{ tag = "col gap-medium auto-y size-full-0 align-x-center align-y-center" },
					{
						ProductDetailsContainer = productDetailsContainer or React.createElement(
							View,
							{ tag = "col gap-medium auto-y size-full-0 align-x-center align-y-center", LayoutOrder = 1 },
							{
								ProductDetails = if props.purchaseModalType == UnifiedPurchaseModalTypeEnum.MultiItem
									then React.createElement(PriceSummary, {
										amount = v,
										itemPrice = itemPrice,
									})
									else React.createElement(UnifiedProductDetails, {
										isPortrait = false,
										itemIcon = props.product.itemIcon,
										itemName = props.product.itemName,
										itemRobuxCost = v,
										itemPrice = itemPrice,
										itemDisplayPrice = if FFlagEnableUnifiedPurchaseFlowForDevSubs
											then props.product.itemDisplayPrice
											else nil,

										priceSuffix = perMonth,
										model = props.product.model,
									}),
							}
						),
						PostPurchaseActions = postPurchaseActions2,
					}
				),
			}
		),

		Actions = React.createElement(
			Sheet.Actions,
			{ LayoutOrder = 3 },
			{
				React.createElement(
					View,
					{ tag = "row wrap auto-xy align-y-center align-x-center size-full-0 gap-medium", LayoutOrder = 1 },
					{
						BuyButton = React.createElement(Button, {
							text = text,
							onActivated = onActivated,
							inputDelay = if props.buttons.buyItemEnableInputDelayed and not initialButtonDisableDelay
								then 2.5
								else 0,

							isDisabled = isDisabled,
							ref = ref,
							fillBehavior = FillBehavior.Fill,
							variant = ButtonVariant.Emphasis,
							LayoutOrder = 1,
						}),
						BlackbirdUpsellBanner = if props.BlackbirdUpsellBannerProductInfo and props.onBlackbirdUpsellActivated
							then React.createElement(BlackbirdUpsellBanner, {
								productInfo = props.BlackbirdUpsellBannerProductInfo,
								onActivated = props.onBlackbirdUpsellActivated,
								bannerText = if FFlagLuaAppsEnablePromptVIPServerPurchase and props.purchaseModalType == UnifiedPurchaseModalTypeEnum.VIPServer
									then localization.FreeWithPlus
									else nil,
								LayoutOrder = 2,
							})
							else nil,

						TestPurchaseDisclaimer = if props.isTestPurchase
							then React.createElement(Text, {
								Text = localization.TestPurchaseDisclaimer,
								tag = "auto-y size-full-0 text-caption-small text-align-x-center text-wrap wrap",
								LayoutOrder = 3,
							})
							else nil,

						SubscribeTerms = subscribeTerms,
					}
				),
			}
		),
	})
end

local function UnifiedProductPurchaseModalContainer(props)
	return React.createElement(
		LocalizationProvider,
		{
			localization = Localization.new(LocalizationService.RobloxLocaleId),
		},
		{
			ProductPurchaseModal = React.createElement(UnifiedProductPurchaseModal, props),
		}
	)
end

return UnifiedProductPurchaseModalContainer