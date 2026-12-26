local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)
local SharedFlags = require(parent.SharedFlags)

local Foundation = require(parent.Foundation)
local View = Foundation.View
local Text = Foundation.Text
local ButtonGroup = Foundation.ButtonGroup
local ButtonVariant = Foundation.Enums.ButtonVariant
local FillBehavior = Foundation.Enums.FillBehavior
local Orientation = Foundation.Enums.Orientation
local Sheet = Foundation.Sheet
local useScaledValue = Foundation.Hooks.useScaledValue
local Enums = Foundation.Enums
local getIconRichText = Foundation.Utility.getIconRichText

local LocalizationService = game:GetService("LocalizationService")
local Localization = require(parent.AppLocales).Localization
local Localization2 = require(parent.Localization)
local LocalizationProvider = Localization2.LocalizationProvider
local useLocalization = Localization2.Hooks.useLocalization

local UnifiedProductDetails = require(Package.Generic.UnifiedProductDetails)
local YellowBadge = require(Package.Generic.YellowBadge)
local GrayBadge = require(Package.Generic.GrayBadge)
local PriceSummary = require(Package.Generic.PriceSummary)
local UnifiedPurchaseModalHeader = require(Package.Generic.UnifiedPurchaseModalHeader)
local ProductDetailsContainer = require(Package.Generic.ProductDetailsContainer)
local CartPricingLoading = require(Package.ProductPurchase.v4.CartPricingLoading)
local buildCartPricingOfferCheckboxes = require(Package.ProductPurchase.v4.buildCartPricingOfferCheckboxes)
local useCartPricing = require(Package.ProductPurchase.v4.useCartPricing)

local useInitialButtonDisableDelay = require(Package.Generic.Hooks.useInitialButtonDisableDelay)
local useFocusNavigationRefs = require(Package.Generic.Hooks.useFocusNavigationRefs)

local useManageRecommendationsMenuViewModel = require(Package.Generic.ManageRecommendationsMenu.useManageRecommendationsMenuViewModel)

local ManageRecommendationsMenuView = require(Package.Generic.ManageRecommendationsMenu.ManageRecommendationsMenuView)

local UnifiedPurchaseModalTypeEnum = require(Package.Enums.UnifiedPurchaseModalTypeEnum)
local cartPricingResponseLineItem = require(Package.ProductPurchase.v4.cartPricingResponseLineItem)

local formatNumber = require(Package.Utility.formatNumber)
local getUpsellBadgeInfo = require(Package.Utility.getUpsellBadgeInfo)

local Constants = require(Package.Generic.Constants)

local UNIFIED_ROBUX_UPSELL_MODAL_MIN_HEIGHT_PIXELS_SINGLE_PACKAGE = Constants.UNIFIED_ROBUX_UPSELL_MODAL_MIN_HEIGHT_PIXELS_SINGLE_PACKAGE

local UNIFIED_ROBUX_UPSELL_MODAL_MIN_HEIGHT_PIXELS_DEFAULT = Constants.UNIFIED_ROBUX_UPSELL_MODAL_MIN_HEIGHT_PIXELS_DEFAULT

local UNIFIED_ROBUX_UPSELL_MODAL_MIN_HEIGHT_PIXELS_WITH_MULTIPLE_PACKAGES = Constants.UNIFIED_ROBUX_UPSELL_MODAL_MIN_HEIGHT_PIXELS_WITH_MULTIPLE_PACKAGES

local FFlagAXMISWithBlackbird = SharedFlags.FFlagAXMISWithBlackbird

local FFlagEnableRobuxUpsellPlusButtonExperiment = require(Package.Flags.FFlagEnableRobuxUpsellPlusButtonExperiment)

local FFlagUnifiedPurchaseFlowMarketplaceUIImprovements = require(Package.Parent.SharedFlags).FFlagUnifiedPurchaseFlowMarketplaceUIImprovements
local defineFastInt = game:DefineFastInt("CompactUpsellModalBreakpoint", 400)

local FFlagEnableUnifiedPurchaseFlowForDevSubs = require(Package.Parent.SharedFlags).FFlagEnableUnifiedPurchaseFlowForDevSubs
local FFlagShouldFixDevSubsFlashingTitle = require(Package.Flags.FFlagShouldFixDevSubsFlashingTitle)

local GetFFlagIAPExperienceEnableMultiDisplayUpsell = require(Package.Flags.GetFFlagIAPExperienceEnableMultiDisplayUpsell)

local GetFFlagIAPExperienceUseUpsellBadgeHelper = require(Package.Flags.GetFFlagIAPExperienceUseUpsellBadgeHelper)
local FFlagFixUpsellModalUnevenLayout = require(Package.Flags.FFlagFixUpsellModalUnevenLayout)

local FFlagPurchasePromptVLOPUpsellSettingsEntryPoint = require(Package.Flags.FFlagPurchasePromptVLOPUpsellSettingsEntryPoint)

local FFlagPurchasePromptVLOPAppUpsellSettingsEntryPoint = require(Package.Flags.FFlagPurchasePromptVLOPAppUpsellSettingsEntryPoint)

local FFlagLuaAppsEnablePromptVIPServerPurchase = require(Package.Parent.SharedFlags).FFlagLuaAppsEnablePromptVIPServerPurchase

local GetUpsellSuggestionsTypes = require(Package.Api.PaymentsGateway.GetUpsellSuggestionsTypes)
local BadgeType = require(Package.Enums.BadgeType)
local VirtualItemBadgeType = require(Package.Enums.VirtualItemBadgeType)
local PricingTypes = require(Package.ProductPurchase.PricingTypes)

local function UpsellProductDetailsLegacyImpl(props, localization)
	local text
	if props.badgeType == BadgeType.Popular then
		text = localization.Popular
	elseif props.badgeType == BadgeType.LastPurchased then
		text = localization.LastPurchased
	end

	local icon = props.badgeType == BadgeType.Popular and "icons/menu/fire_fill" or nil

	local text2 = "size-full-1400 radius-medium padding-x-large row"
	local tag
	if props.selected then
		tag = text2 .. " bg-surface-200 stroke-system-contrast stroke-thick"
	else
		tag = text2 .. " bg-surface-300 stroke-emphasis stroke-standard"
	end

	local tag2 = props.isCompact and "auto-xy text-title-small content-emphasis text-align-x-left"
		or "auto-xy text-title-large content-emphasis text-align-x-left"

	local tag3 = props.isCompact and "auto-xy text-title-small content-muted text-align-x-left"
		or "auto-xy text-title-large content-muted text-align-x-left"

	local tag4 = props.isCompact and "auto-xy text-title-small content-emphasis text-align-x-right"
		or "auto-xy text-title-large content-emphasis text-align-x-right"

	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		onActivated = props.onSelected,
		tag = tag,
		Size = if props.isCompact then UDim2.new(1, 0, 0, 40) else nil,
	}, {
		LeftSide = React.createElement(View, {
			LayoutOrder = 1,
			tag = { ["row align-y-center gap-small"] = true, ["align-x-start"] = true },
			Size = UDim2.new(0.5, 0, 1, 0),
		}, {
			RobuxAmount = React.createElement(Text, {
				LayoutOrder = 1,
				Text = utf8.char(57346) .. " "
					.. formatNumber(LocalizationService.RobloxLocaleId, props.product.robuxAmount),
				tag = tag2,
			}),
			RobuxAmountBonus = props.product.robuxAmountBeforeBonus and React.createElement(Text, {
				LayoutOrder = 2,
				RichText = true,
				Text = "<s>" .. utf8.char(57346) .. formatNumber(
					LocalizationService.RobloxLocaleId,
					props.product.robuxAmountBeforeBonus
				) .. "</s>",
				tag = tag3,
			}),
		}),
		RightSide = React.createElement(View, {
			LayoutOrder = 2,
			tag = "row align-x-right align-y-center gap-large",
			Size = UDim2.new(0.5, 0, 1, 0),
		}, {
			Badge = if text
				then React.createElement(YellowBadge, {
					LayoutOrder = 1,
					Text = text,
					Icon = icon,
				})
				else nil,

			RobuxPrice = React.createElement(Text, {
				LayoutOrder = 2,
				Text = props.product.price or "",
				tag = tag4,
			}),
		}),
	})
end

local function UpsellProductDetailsMultiDisplayFixedImpl(props, localization)
	local text, iconName

	if GetFFlagIAPExperienceUseUpsellBadgeHelper() then
		local upsellBadgeInfo = getUpsellBadgeInfo(props.badgeType, localization)
		text = upsellBadgeInfo.text
		iconName = upsellBadgeInfo.icon
	else
		if props.badgeType == BadgeType.Popular then
			text = localization.Popular
		elseif props.badgeType == BadgeType.LastPurchased then
			text = localization.LastPurchased
		elseif props.badgeType == BadgeType.ForYou then
			text = localization.ForYouItem
		elseif props.badgeType == BadgeType.BetterValue then
			text = localization.BetterValue
		else
			text = nil
		end

		if props.badgeType == BadgeType.Popular then
			iconName = Enums.IconName.Flame
		elseif props.badgeType == BadgeType.ForYou then
			iconName = Enums.IconName.CircleStar
		elseif props.badgeType == BadgeType.BetterValue then
			iconName = Enums.IconName.Tag
		else
			iconName = nil
		end
	end
	local text2 = props.isCompact and "size-full-1000 radius-medium padding-small row"
		or "size-full-1400 radius-medium padding-x-large row"

	local tag
	if props.selected then
		tag = text2 .. " bg-surface-200 stroke-system-contrast stroke-thick"
	else
		tag = text2 .. " bg-surface-300 stroke-default stroke-standard"
	end

	local tag2 = props.isCompact and "auto-xy text-title-small content-emphasis text-align-x-left"
		or "auto-xy text-heading-small content-emphasis text-align-x-left"

	local tag3 = props.isCompact and "auto-xy text-title-small content-muted text-align-x-left"
		or "auto-xy text-title-medium content-muted text-align-x-left"

	local tag4 = props.isCompact and "auto-xy text-title-small content-emphasis text-align-x-right"
		or "auto-xy text-title-large content-emphasis text-align-x-right"

	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		onActivated = props.onSelected,
		tag = tag,
	}, {
		LeftSide = React.createElement(View, {
			LayoutOrder = 1,
			tag = "row align-x-left align-y-center gap-small",
			Size = UDim2.new(0.5, 0, 1, 0),
		}, {
			RobuxAmount = React.createElement(Text, {
				LayoutOrder = 1,
				RichText = true,
				Text = getIconRichText(Enums.IconName.Robux) .. " "
					.. formatNumber(LocalizationService.RobloxLocaleId, props.product.robuxAmount),
				tag = tag2,
			}),
			RobuxAmountBonus = props.product.robuxAmountBeforeBonus and React.createElement(Text, {
				LayoutOrder = 2,
				RichText = true,
				Text = "<s>" .. getIconRichText(Enums.IconName.Robux) .. formatNumber(
					LocalizationService.RobloxLocaleId,
					props.product.robuxAmountBeforeBonus
				) .. "</s>",
				tag = tag3,
			}),
			Badge = if text
				then React.createElement(GrayBadge, {
					LayoutOrder = 3,
					Text = text,
					iconName = iconName,
				})
				else nil,
		}),

		RightSide = React.createElement(View, {
			LayoutOrder = 2,
			tag = "row align-x-right align-y-center gap-large",
			Size = UDim2.new(0.5, 0, 1, 0),
		}, {
			RobuxPrice = React.createElement(Text, {
				LayoutOrder = 1,
				Text = props.product.price or "",
				tag = tag4,
			}),
		}),
	})
end

local function UpsellProductDetailsMultiDisplayImpl(props, localization)
	local text, iconName

	if GetFFlagIAPExperienceUseUpsellBadgeHelper() then
		local upsellBadgeInfo = getUpsellBadgeInfo(props.badgeType, localization)
		text = upsellBadgeInfo.text
		iconName = upsellBadgeInfo.icon
	else
		if props.badgeType == BadgeType.Popular then
			text = localization.Popular
		elseif props.badgeType == BadgeType.LastPurchased then
			text = localization.LastPurchased
		elseif props.badgeType == BadgeType.ForYou then
			text = localization.ForYouItem
		elseif props.badgeType == BadgeType.BetterValue then
			text = localization.BetterValue
		else
			text = nil
		end

		if props.badgeType == BadgeType.Popular then
			iconName = Enums.IconName.Flame
		elseif props.badgeType == BadgeType.ForYou then
			iconName = Enums.IconName.CircleStar
		elseif props.badgeType == BadgeType.BetterValue then
			iconName = Enums.IconName.Tag
		else
			iconName = nil
		end
	end
	local text2 = props.isCompact and "size-full-0 auto-y radius-medium padding-small row"
		or "col align-x-left gap-medium size-full-0 auto-y padding-medium radius-medium"

	local tag
	if props.selected then
		tag = text2 .. " bg-surface-200 stroke-system-contrast stroke-thick"
	else
		tag = text2 .. " bg-surface-300 stroke-default stroke-standard"
	end

	local tag2 = props.isCompact and "auto-xy text-title-small content-emphasis text-align-x-left"
		or "auto-xy text-heading-small content-emphasis text-align-x-left"

	local tag3 = props.isCompact and "auto-xy text-title-small content-muted text-align-x-left"
		or "auto-xy text-title-medium content-muted text-align-x-left"

	local tag4 = props.isCompact and "auto-xy text-title-small content-emphasis text-align-x-right"
		or "auto-xy text-title-large content-emphasis text-align-x-right"

	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		onActivated = props.onSelected,
		tag = tag,
		Size = if props.isCompact then UDim2.new(1, 0, 0, 40) else nil,
	}, {
		LeftSide = React.createElement(View, {
			LayoutOrder = 1,
			tag = {
				["row align-x-left align-y-center gap-small"] = true,
				["size-full-0 auto-y"] = not props.isCompact,
			},
			Size = if props.isCompact then UDim2.new(0.65, 0, 1, 0) else nil,
		}, {
			RobuxAmount = React.createElement(Text, {
				LayoutOrder = 1,
				RichText = true,
				Text = getIconRichText(Enums.IconName.Robux) .. " "
					.. formatNumber(LocalizationService.RobloxLocaleId, props.product.robuxAmount),
				tag = tag2,
			}),
			RobuxAmountBonus = props.product.robuxAmountBeforeBonus and React.createElement(Text, {
				LayoutOrder = 2,
				RichText = true,
				Text = "<s>" .. getIconRichText(Enums.IconName.Robux) .. formatNumber(
					LocalizationService.RobloxLocaleId,
					props.product.robuxAmountBeforeBonus
				) .. "</s>",
				tag = tag3,
			}),
			Badge = if text
				then React.createElement(GrayBadge, {
					LayoutOrder = 3,
					Text = text,
					iconName = iconName,
				})
				else nil,
		}),

		RightSide = React.createElement(View, {
			LayoutOrder = 2,
			tag = {
				["row align-x-right align-y-center gap-large"] = true,
				["size-full-0 auto-y"] = not props.isCompact,
			},
			Size = if props.isCompact then UDim2.new(0.35, 0, 1, 0) else nil,
		}, {
			RobuxPrice = React.createElement(Text, {
				LayoutOrder = 1,
				Text = props.product.price or "",
				tag = tag4,
			}),
		}),
	})
end

local function UpsellProductDetails(props)
	local localization = useLocalization({
		Popular = "IAPExperience.RobuxUpsell.Text.PopularItem",
		LastPurchased = "IAPExperience.RobuxUpsell.Text.LastPurchased",
		ForYouItem = "IAPExperience.RobuxUpsell.Text.ForYou",
		BetterValue = "IAPExperience.RobuxUpsell.Text.BetterValue",
		BestValue = "IAPExperience.RobuxUpsell.Text.BestValue",
	})
	if GetFFlagIAPExperienceEnableMultiDisplayUpsell() then
		if FFlagFixUpsellModalUnevenLayout then
			return UpsellProductDetailsMultiDisplayFixedImpl(props, localization)
		end
		return UpsellProductDetailsMultiDisplayImpl(props, localization)
	end
	return UpsellProductDetailsLegacyImpl(props, localization)
end

local function resolveRobloxPlusCta(props) -- 1 equivalent call inferred from this helper
	local robloxPlusDiscountPercentage = props.robloxPlusDiscountPercentage
	if type(robloxPlusDiscountPercentage) ~= "number" then
		return nil, nil
	end
	return robloxPlusDiscountPercentage, props.onRobloxPlusButtonActivated
end

local function getFocusRootFocusable(manageRecommendationsMenuViewModel): boolean? -- 1 equivalent call inferred from this helper
	return if manageRecommendationsMenuViewModel then not manageRecommendationsMenuViewModel.isActive else nil
end

local function getManageRecommendationsMenuProps(manageRecommendationsMenuViewModel) -- 1 equivalent call inferred from this helper
	return if manageRecommendationsMenuViewModel then manageRecommendationsMenuViewModel.viewProps else nil
end

local function UnifiedRobuxUpsellModal(props)
	local robloxPlusCta
	local onActivated
	if FFlagEnableRobuxUpsellPlusButtonExperiment then
		robloxPlusCta, onActivated = resolveRobloxPlusCta(props) -- inferred equivalent call
	end
	local cartPricing = useCartPricing({
		product = props.product,
		purchaseModalType = props.purchaseModalType,
		cartPricingResponse = props.cartPricingResponse,
		onCartOfferAppliedChanged = props.onCartOfferAppliedChanged,
	})

	local product = React.useMemo(function()
		if cartPricing.showCartOfferUi then
			return cartPricing.mergedProductForDetails
		end
		return props.product
	end, { props.product, cartPricing.showCartOfferUi, cartPricing.mergedProductForDetails })

	local localization = useLocalization({
		Buy = "IAPExperience.PurchasePrompt.Action.Buy",
		GetTenPercentOff = if robloxPlusCta ~= nil
			then {
				"IAPExperience.RobuxUpsell.Action.GetPercentOff",
				discountPercentage = robloxPlusCta,
			}
			else nil,

		Subscribe = FFlagEnableUnifiedPurchaseFlowForDevSubs and "Feature.Subscription.Action.Subscribe" or nil,
		DisclosurePayment = "IAPExperience.RobuxUpsell.Text.DisclosurePayment",
		DisclosureTermsURL = "IAPExperience.RobuxUpsell.Text.DisclosureTermsURL",
		TermsOfUse = "IAPExperience.RobuxUpsell.Text.TermsOfUse",
		BuyRobuxAndExperience = "IAPExperience.PurchasePrompt.BuyRobuxAndExperience",
		BuyRobuxAndItem = "IAPExperience.PurchasePrompt.Title.BuyRobuxAndItem",
		BuyRobuxAndItems = "IAPExperience.PurchasePrompt.Title.BuyRobuxAndItems",
		BuyRobuxOnly = FFlagAXMISWithBlackbird and "IAPExperience.PurchasePrompt.Title.BuyRobuxOnly" or nil,
		BuyRobuxAndAvatar = FFlagUnifiedPurchaseFlowMarketplaceUIImprovements
			and "IAPExperience.PurchasePrompt.Header.BuyRobuxAndAvatar"
			or nil,

		BuyRobuxAndSubscription = FFlagEnableUnifiedPurchaseFlowForDevSubs
			and "IAPExperience.PurchasePrompt.BuyRobuxAndSubscription"
			or nil,

		PerMonth = (FFlagEnableUnifiedPurchaseFlowForDevSubs or FFlagLuaAppsEnablePromptVIPServerPurchase)
			and "Feature.Subscription.Text.PerMonth"
			or nil,
	})

	local isCompact
	if
		FFlagEnableUnifiedPurchaseFlowForDevSubs
		and props.purchaseModalType == UnifiedPurchaseModalTypeEnum.DeveloperSubscription
	then
		isCompact = props.screenSize.Y > 0 and props.screenSize.Y < defineFastInt
	else
		isCompact = props.screenSize.Y < defineFastInt
	end

	local isDisabled = useInitialButtonDisableDelay(false)

	local state, setState = React.useState(UNIFIED_ROBUX_UPSELL_MODAL_MIN_HEIGHT_PIXELS_DEFAULT)

	React.useEffect(function()
		if GetFFlagIAPExperienceEnableMultiDisplayUpsell() and not FFlagFixUpsellModalUnevenLayout then
			if
				FFlagEnableUnifiedPurchaseFlowForDevSubs
				and props.purchaseModalType == UnifiedPurchaseModalTypeEnum.DeveloperSubscription
			then
				setState(UNIFIED_ROBUX_UPSELL_MODAL_MIN_HEIGHT_PIXELS_WITH_MULTIPLE_PACKAGES)
				return
			end
			local len = #props.upsellSuggestions
			if len == 1 then
				setState(UNIFIED_ROBUX_UPSELL_MODAL_MIN_HEIGHT_PIXELS_SINGLE_PACKAGE)
			elseif len == 2 then
				setState(UNIFIED_ROBUX_UPSELL_MODAL_MIN_HEIGHT_PIXELS_DEFAULT)
			else
				setState(UNIFIED_ROBUX_UPSELL_MODAL_MIN_HEIGHT_PIXELS_WITH_MULTIPLE_PACKAGES)
			end
			return
		end
		if #props.upsellSuggestions > 1 then
			setState(UNIFIED_ROBUX_UPSELL_MODAL_MIN_HEIGHT_PIXELS_WITH_MULTIPLE_PACKAGES)
		end

		if
			FFlagEnableUnifiedPurchaseFlowForDevSubs
			and props.purchaseModalType == UnifiedPurchaseModalTypeEnum.DeveloperSubscription
		then
			setState(UNIFIED_ROBUX_UPSELL_MODAL_MIN_HEIGHT_PIXELS_WITH_MULTIPLE_PACKAGES)
		end
	end, { props.upsellSuggestions, props.purchaseModalType })

	local scaledValue = useScaledValue(state or 0)

	local titleText, setTitleText = React.useState(localization.BuyRobuxAndItem)
	React.useEffect(
		function()
			local purchaseModalType = props.purchaseModalType

			if
				FFlagEnableUnifiedPurchaseFlowForDevSubs
				and purchaseModalType == UnifiedPurchaseModalTypeEnum.DeveloperSubscription
			then
				local v = localization.BuyRobuxAndItem

				if
					FFlagShouldFixDevSubsFlashingTitle
					and localization.BuyRobuxAndSubscription
					and localization.BuyRobuxAndSubscription ~= ""
				then
					v = localization.BuyRobuxAndSubscription
				end
				setTitleText(v)
			elseif purchaseModalType == UnifiedPurchaseModalTypeEnum.MultiItem then
				if FFlagAXMISWithBlackbird then
					if
						FFlagUnifiedPurchaseFlowMarketplaceUIImprovements
						and props.product.itemName ~= "RobuxUpsell"
					then
						setTitleText(localization.BuyRobuxAndAvatar)
					else
						setTitleText(localization.BuyRobuxOnly)
					end
				elseif FFlagUnifiedPurchaseFlowMarketplaceUIImprovements then
					setTitleText(localization.BuyRobuxAndAvatar)
				else
					setTitleText(localization.BuyRobuxAndItems)
				end
			elseif purchaseModalType == UnifiedPurchaseModalTypeEnum.Experience then
				setTitleText(localization.BuyRobuxAndExperience)
			else
				setTitleText(localization.BuyRobuxAndItem)
			end
		end,
		{
			props.purchaseModalType,
			localization.BuyRobuxAndAvatar,
			localization.BuyRobuxAndExperience,
			localization.BuyRobuxAndItem,
			localization.BuyRobuxAndItems,
			localization.BuyRobuxAndSubscription,
			if FFlagAXMISWithBlackbird then props.product.itemName else nil,
			if FFlagAXMISWithBlackbird then localization.BuyRobuxOnly else nil,
		}
	)

	local manageRecommendationsMenuViewModel
	if FFlagPurchasePromptVLOPUpsellSettingsEntryPoint or FFlagPurchasePromptVLOPAppUpsellSettingsEntryPoint then
		manageRecommendationsMenuViewModel = useManageRecommendationsMenuViewModel(
			if FFlagPurchasePromptVLOPAppUpsellSettingsEntryPoint then props.isMarketplacePurchase else nil
		)
	end

	local focusNavigationRefs, ref = useFocusNavigationRefs(
		props.buttons.cancelPurchaseActivated,
		props.onBuyItemButtonMounted,
		if FFlagPurchasePromptVLOPUpsellSettingsEntryPoint or FFlagPurchasePromptVLOPAppUpsellSettingsEntryPoint then getFocusRootFocusable(manageRecommendationsMenuViewModel) else nil -- inferred equivalent call
	)

	React.useEffect(function() end, { props.upsellSuggestions })

	local function fn(layoutOrder: number) -- 3 equivalent calls inferred from this helper
		props.onUpsellSuggestionsSelected(layoutOrder)
	end

	local parts = string.split(localization.DisclosureTermsURL, " {termsofuse} ")
	local text = localization.TermsOfUse
	if props.termsOfUseActivated then
		text = "<u>" .. text .. "</u>"
	end

	local isDeveloperSubscription = FFlagEnableUnifiedPurchaseFlowForDevSubs
		and props.purchaseModalType == UnifiedPurchaseModalTypeEnum.DeveloperSubscription

	local perMonth
	if isDeveloperSubscription then
		perMonth = localization.PerMonth
	elseif FFlagLuaAppsEnablePromptVIPServerPurchase and props.isMonthlyPrice then
		perMonth = localization.PerMonth
	end

	local text2 = if isDeveloperSubscription then localization.Subscribe else localization.Buy

	local cartPricingOfferCheckboxes = buildCartPricingOfferCheckboxes({
		cartPricing = cartPricing,
		isDisabled = props.isCartPricingLoading == true or isDisabled,
	})

	local postPurchaseActions
	if next(cartPricingOfferCheckboxes) then
		postPurchaseActions = React.createElement(
			View,
			{ tag = "col gap-medium size-full-0 auto-y", LayoutOrder = 3 },
			cartPricingOfferCheckboxes
		)
	end

	local element = React.createElement(ProductDetailsContainer, {
		purchaseModalType = props.purchaseModalType,
		product = product,
		isCompact = isCompact,
		model = product.model,
		priceSuffix = perMonth,
		includePriceSuffixOnOriginal = if FFlagLuaAppsEnablePromptVIPServerPurchase then props.isMonthlyPrice else nil,
		hideDiscountSummary = props.isCartPricingLoading,
		savingsSummary = cartPricing.cartPricingSavingsSummary,
		manageRecommendationsMenu = if FFlagPurchasePromptVLOPUpsellSettingsEntryPoint or FFlagPurchasePromptVLOPAppUpsellSettingsEntryPoint
			then getManageRecommendationsMenuProps(manageRecommendationsMenuViewModel) -- inferred equivalent call
			else nil,
	})

	local fFlagIAPExperienceEnableMultiDisplayUpsell = GetFFlagIAPExperienceEnableMultiDisplayUpsell()
	local tag = fFlagIAPExperienceEnableMultiDisplayUpsell
		and "col align-x-center align-y-start gap-medium size-full-0 auto-y"
		or "col gap-medium auto-y size-full-0 align-x-center align-y-start"
	local tag2 = fFlagIAPExperienceEnableMultiDisplayUpsell
		and "col align-x-center align-y-start gap-medium size-full-0 auto-y padding-x-xsmall"
		or "col gap-medium auto-y size-full-0 align-x-center align-y-center padding-x-xsmall padding-y-small padding-bottom-xxlarge"
	local text3 = fFlagIAPExperienceEnableMultiDisplayUpsell
		and "row wrap align-x-center align-y-center gap-medium size-full-0 auto-y"
		or "row wrap auto-xy align-y-center align-x-center size-full-0 gap-medium"
	local tag3 = onActivated and "col gap-small size-full-0 auto-y" or text3
	local tag4 = fFlagIAPExperienceEnableMultiDisplayUpsell
		and "row wrap align-x-left align-y-center gap-xxsmall size-full-0 auto-y"
		or "row wrap auto-y align-y-center align-x-center size-full-0 gap-xxsmall"
	local size = isCompact and "Small" or fFlagIAPExperienceEnableMultiDisplayUpsell and "Medium" or nil
	local props2 = {
		LayoutOrder = 1,
		text = text2,
		onActivated = props.buttons.buyItemActivated,
		inputDelay = if props.buttons.buyItemEnableInputDelayed and not isDisabled then 2.5 else 0,
		isDisabled = isDisabled,
		ref = ref,
		fillBehavior = FillBehavior.Fill,
		variant = ButtonVariant.Emphasis,
		size = size,
	}

	local tag5 = fFlagIAPExperienceEnableMultiDisplayUpsell
		and "col align-x-center align-y-center gap-medium size-full-0 auto-y"
		or "col gap-medium auto-y size-full-0 align-x-center align-y-center"
	local createElement = React.createElement
	local root = Sheet.Root
	local props3 = {
		onClose = props.buttons.cancelPurchaseActivated,
		snapPoints = { scaledValue, 0.8 },
		centerSheetHeight = if FFlagFixUpsellModalUnevenLayout then nil
			elseif fFlagIAPExperienceEnableMultiDisplayUpsell then scaledValue
			else nil,
		preferCenterSheet = true,

		ref = if isDisabled then nil else focusNavigationRefs,
	}
	local header = React.createElement(
		Sheet.Header,
		{
			hasCloseAffordance = if FFlagUnifiedPurchaseFlowMarketplaceUIImprovements
				then (if props.hideUserRobuxBalance then true else nil)
				else nil,
		},
		{
			ModalHeader = React.createElement(UnifiedPurchaseModalHeader, {
				titleText = titleText,
				robuxBalanceAmount = props.userBalance,
				hideUserRobuxBalance =
					if FFlagUnifiedPurchaseFlowMarketplaceUIImprovements then props.hideUserRobuxBalance else nil,
			}),
		}
	)

	local reactCreateElement = React.createElement
	local content = Sheet.Content
	local props4 = { LayoutOrder = 2 }
	local createElement2 = React.createElement
	local props5 = { tag = tag }

	local productDetailsContainer = element or React.createElement(View, {
		tag = tag5,
		LayoutOrder = 1,
	}, {
		ProductDetails = if props.purchaseModalType == UnifiedPurchaseModalTypeEnum.MultiItem
			then React.createElement(PriceSummary, { amount = props.product.itemRobuxCost })
			else React.createElement(UnifiedProductDetails, {
				isPortrait = false,
				isCompact = isCompact,
				itemIcon = product.itemIcon,
				itemName = product.itemName,
				itemRobuxCost = product.itemRobuxCost,
				model = product.model,
				priceSuffix = perMonth,
				includePriceSuffixOnOriginal =
					if FFlagLuaAppsEnablePromptVIPServerPurchase then props.isMonthlyPrice else nil,
			}),
	})

	local cartPricingLoading = React.createElement(CartPricingLoading, {
		isLoading = props.isCartPricingLoading,
		LayoutOrder = 1,
	})

	local createElement3 = React.createElement

	local props6 = {
		LayoutOrder = 2,
		tag = tag2,
	}
	local children

	if fFlagIAPExperienceEnableMultiDisplayUpsell then
		children = {}
		for layoutOrder, product2 in ipairs(props.upsellSuggestions) do
			children["UpsellPackage" .. tostring(layoutOrder)] = React.createElement(UpsellProductDetails, {
				layoutOrder = layoutOrder,
				product = product2,
				selected = props.selectedUpsellIndex == layoutOrder,
				isCompact = isCompact,
				onSelected = function()
					fn(layoutOrder) -- inferred equivalent call
				end,
				badgeType = product2.badgeType,
			})
		end
	else
		children = {
			UpsellPackage1 = React.createElement(UpsellProductDetails, {
				layoutOrder = 1,
				product = props.upsellSuggestions[1],
				selected = props.selectedUpsellIndex == 1,
				isCompact = isCompact,
				onSelected = function()
					fn(1) -- inferred equivalent call
				end,
			}),
			UpsellPackage2 = if #props.upsellSuggestions > 1
				then React.createElement(UpsellProductDetails, {
					layoutOrder = 2,
					product = props.upsellSuggestions[2],
					selected = props.selectedUpsellIndex == 2,
					isCompact = isCompact,
					onSelected = function()
						fn(2) -- inferred equivalent call
					end,
					badgeType = props.upsellSuggestions[2].badgeType,
				})
				else nil,
		}
	end

	local children2 = {
		ProductDetailsContainer = productDetailsContainer,
		CartPricingLoading = cartPricingLoading,
		PostPurchaseActions = postPurchaseActions,
		UpsellSuggestions = createElement3(View, props6, children),
	}
	local children3 = {
		SheetContentContainer = createElement2(View, props5, children2),
	}
	local children4 = {
		Header = header,
		Content = reactCreateElement(content, props4, children3),

		Actions = React.createElement(
			Sheet.Actions,
			{ LayoutOrder = 3 },
			{
				React.createElement(View, {
					LayoutOrder = 1,
					tag = tag3,
				}, {
					BuyAndPlusRow = if onActivated
						then React.createElement(ButtonGroup, {
							LayoutOrder = 1,
							orientation = Orientation.Vertical,
							size = size,
							buttons = {
								{
									text = props2.text,
									onActivated = props2.onActivated,
									inputDelay = props2.inputDelay,
									isDisabled = props2.isDisabled,
									ref = props2.ref,
									variant = props2.variant,
								},
								{
									text = localization.GetTenPercentOff,
									onActivated = onActivated,
									isDisabled = isDisabled,
									variant = ButtonVariant.Standard,
									icon = Enums.IconName.RobloxPlus,
								},
							},
						})
						else React.createElement(Foundation.Button, props2),
					DisclosureTerms = React.createElement(View, {
						LayoutOrder = 2,
						tag = tag4,
					}, {
						DisclosurePayment = React.createElement(Text, {
							LayoutOrder = 1,
							Text = localization.DisclosurePayment,
							tag = "auto-xy text-body content-default text-align-x-left content-muted text-caption-small",
						}),
						BeforeText = React.createElement(Text, {
							LayoutOrder = 2,
							Text = parts[1],
							tag = "auto-xy text-body content-default text-align-x-left content-muted text-caption-small",
						}),
						TextLink = React.createElement(Text, {
							LayoutOrder = 3,
							RichText = true,
							Text = text,
							tag = "auto-xy text-body content-default text-align-x-left content-muted text-caption-small",
							onActivated = props.termsOfUseActivated,
						}),
						AfterText = React.createElement(Text, {
							LayoutOrder = 4,
							Text = parts[2],
							tag = "auto-xy text-body content-default text-align-x-left content-muted text-caption-small",
						}),
					}),
				}),
			}
		),
	}
	return createElement(root, props3, children4)
end

local function UnifiedRobuxUpsellModalContainer(props)
	return React.createElement(
		LocalizationProvider,
		{
			localization = Localization.new(LocalizationService.RobloxLocaleId),
		},
		{
			UnifiedRobuxUpsellModal = React.createElement(UnifiedRobuxUpsellModal, props),
		}
	)
end

return UnifiedRobuxUpsellModalContainer