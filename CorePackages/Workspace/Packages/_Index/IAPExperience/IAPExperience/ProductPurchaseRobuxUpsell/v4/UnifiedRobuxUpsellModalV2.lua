local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)
local SharedFlags = require(parent.SharedFlags)

local Foundation = require(parent.Foundation)
local View = Foundation.View
local Text = Foundation.Text
local Checkbox = Foundation.Checkbox
local ButtonVariant = Foundation.Enums.ButtonVariant
local ButtonGroup = Foundation.ButtonGroup
local Dialog = Foundation.Dialog
local DialogSize = Foundation.Enums.DialogSize
local Orientation = Foundation.Enums.Orientation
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
local ProductDetailsContainer = require(Package.Generic.ProductDetailsContainer)
local CartPricingLoading = require(Package.ProductPurchase.v4.CartPricingLoading)
local buildCartPricingOfferCheckboxes = require(Package.ProductPurchase.v4.buildCartPricingOfferCheckboxes)
local useCartPricing = require(Package.ProductPurchase.v4.useCartPricing)

local useFocusNavigationRefs = require(Package.Generic.Hooks.useFocusNavigationRefs)

local useManageRecommendationsMenuViewModel = require(Package.Generic.ManageRecommendationsMenu.useManageRecommendationsMenuViewModel)

local ManageRecommendationsMenuView = require(Package.Generic.ManageRecommendationsMenu.ManageRecommendationsMenuView)

local UnifiedPurchaseModalTypeEnum = require(Package.Enums.UnifiedPurchaseModalTypeEnum)

local cartPricingResponseLineItem = require(Package.ProductPurchase.v4.cartPricingResponseLineItem)

local formatNumber = require(Package.Utility.formatNumber)
local getUpsellBadgeInfo = require(Package.Utility.getUpsellBadgeInfo)

local FFlagAXMISWithBlackbird = SharedFlags.FFlagAXMISWithBlackbird

local FFlagEnableRobuxUpsellPlusButtonExperiment = require(Package.Flags.FFlagEnableRobuxUpsellPlusButtonExperiment)

local FFlagUnifiedPurchaseFlowMarketplaceUIImprovements = require(Package.Parent.SharedFlags).FFlagUnifiedPurchaseFlowMarketplaceUIImprovements
local defineFastInt = game:DefineFastInt("CompactUpsellModalBreakpoint", 400)

local FFlagEnableUnifiedPurchaseFlowForDevSubs = require(Package.Parent.SharedFlags).FFlagEnableUnifiedPurchaseFlowForDevSubs
local FFlagShouldFixDevSubsFlashingTitle = require(Package.Flags.FFlagShouldFixDevSubsFlashingTitle)

local GetFFlagIAPExperienceEnableMultiDisplayUpsell = require(Package.Flags.GetFFlagIAPExperienceEnableMultiDisplayUpsell)

local GetFFlagIAPExperienceUseUpsellBadgeHelper = require(Package.Flags.GetFFlagIAPExperienceUseUpsellBadgeHelper)

local FFlagPurchasePromptVLOPAppUpsellSettingsEntryPoint = require(Package.Flags.FFlagPurchasePromptVLOPAppUpsellSettingsEntryPoint)

local GetUpsellSuggestionsTypes = require(Package.Api.PaymentsGateway.GetUpsellSuggestionsTypes)
local BadgeType = require(Package.Enums.BadgeType)
local VirtualItemBadgeType = require(Package.Enums.VirtualItemBadgeType)
local UnifiedProductPurchaseModalTypes = require(Package.ProductPurchase.v3.UnifiedProductPurchaseModalTypes)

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
			tag = "row gap-small align-y-center align-x-start",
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
			tag = "row align-y-center align-x-right gap-large",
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
			tag = "row gap-small align-y-center align-x-start",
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
			tag = "row align-y-center align-x-right gap-large",
			Size = UDim2.new(0.5, 0, 1, 0),
		}, {
			RobuxPrice = React.createElement(Text, {
				LayoutOrder = 2,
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
		return UpsellProductDetailsMultiDisplayImpl(props, localization)
	end
	return UpsellProductDetailsLegacyImpl(props, localization)
end

local function getFocusRootFocusable(manageRecommendationsMenuViewModel): boolean? -- 1 equivalent call inferred from this helper
	return if manageRecommendationsMenuViewModel then not manageRecommendationsMenuViewModel.isActive else nil
end

local function getManageRecommendationsMenuProps(manageRecommendationsMenuViewModel) -- 1 equivalent call inferred from this helper
	return if manageRecommendationsMenuViewModel then manageRecommendationsMenuViewModel.viewProps else nil
end

local function UnifiedRobuxUpsellModalV2(props)
	local robloxPlusDiscountPercentage
	if FFlagEnableRobuxUpsellPlusButtonExperiment and type(props.robloxPlusDiscountPercentage) == "number" then
		robloxPlusDiscountPercentage = props.robloxPlusDiscountPercentage
	end

	local onRobloxPlusButtonActivated
	if robloxPlusDiscountPercentage ~= nil then
		onRobloxPlusButtonActivated = props.onRobloxPlusButtonActivated
	end

	local cartPricing = useCartPricing({
		product = props.product,
		purchaseModalType = props.purchaseModalType,
		cartPricingResponse = props.cartPricingResponse,
		onCartOfferAppliedChanged = props.onCartOfferAppliedChanged,
	})

	local postPurchaseActions, setPostPurchaseActions = React.useState(props.postPurchaseActions or {})

	local onActivated = React.useCallback(function()
		if postPurchaseActions and props.setPostPurchaseActions then
			props.setPostPurchaseActions(postPurchaseActions)
		end

		props.buttons.buyItemActivated()
	end, { props.buttons.buyItemActivated, props.setPostPurchaseActions, postPurchaseActions })

	local product = React.useMemo(function()
		if cartPricing.showCartOfferUi then
			return cartPricing.mergedProductForDetails
		end
		return props.product
	end, { props.product, cartPricing.showCartOfferUi, cartPricing.mergedProductForDetails })

	local localization = useLocalization({
		Buy = "IAPExperience.PurchasePrompt.Action.Buy",
		GetTenPercentOff = if robloxPlusDiscountPercentage ~= nil
			then {
				"IAPExperience.RobuxUpsell.Action.GetPercentOff",
				discountPercentage = robloxPlusDiscountPercentage,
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

		PerMonth = FFlagEnableUnifiedPurchaseFlowForDevSubs and "Feature.Subscription.Text.PerMonth" or nil,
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

	local text, setText = React.useState(localization.BuyRobuxAndItem)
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
				setText(v)
			elseif purchaseModalType == UnifiedPurchaseModalTypeEnum.MultiItem then
				if FFlagAXMISWithBlackbird then
					if
						FFlagUnifiedPurchaseFlowMarketplaceUIImprovements
						and props.product.itemName ~= "RobuxUpsell"
					then
						setText(localization.BuyRobuxAndAvatar)
					else
						setText(localization.BuyRobuxOnly)
					end
				elseif FFlagUnifiedPurchaseFlowMarketplaceUIImprovements then
					setText(localization.BuyRobuxAndAvatar)
				else
					setText(localization.BuyRobuxAndItems)
				end
			elseif purchaseModalType == UnifiedPurchaseModalTypeEnum.Experience then
				setText(localization.BuyRobuxAndExperience)
			else
				setText(localization.BuyRobuxAndItem)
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
	if FFlagPurchasePromptVLOPAppUpsellSettingsEntryPoint then
		manageRecommendationsMenuViewModel = useManageRecommendationsMenuViewModel(props.isMarketplacePurchase)
	end

	local ref, ref2 = useFocusNavigationRefs(
		props.buttons.cancelPurchaseActivated,
		props.onBuyItemButtonMounted,
		if FFlagPurchasePromptVLOPAppUpsellSettingsEntryPoint then getFocusRootFocusable(manageRecommendationsMenuViewModel) else nil -- inferred equivalent call
	)

	React.useEffect(function() end, { props.upsellSuggestions })

	local function fn(layoutOrder: number) -- 3 equivalent calls inferred from this helper
		props.onUpsellSuggestionsSelected(layoutOrder)
	end

	local parts = string.split(localization.DisclosureTermsURL, " {termsofuse} ")
	local text2 = localization.TermsOfUse
	if props.termsOfUseActivated then
		text2 = "<u>" .. text2 .. "</u>"
	end

	local isDeveloperSubscription = FFlagEnableUnifiedPurchaseFlowForDevSubs
		and props.purchaseModalType == UnifiedPurchaseModalTypeEnum.DeveloperSubscription

	local perMonth = if isDeveloperSubscription then localization.PerMonth else nil
	local text3 = if isDeveloperSubscription then localization.Subscribe else localization.Buy

	local buyItemDisabled = props.buttons.buyItemDisabled == true or props.isCartPricingLoading == true

	local cartPricingOfferCheckboxes = buildCartPricingOfferCheckboxes({
		cartPricing = cartPricing,
		isDisabled = buyItemDisabled,
	})

	local v = {
		text = text3,
		variant = ButtonVariant.Emphasis,
		onActivated = onActivated,
		isDisabled = buyItemDisabled,
		ref = ref2,
		inputDelay = if props.buttons.buyItemEnableInputDelayed and not buyItemDisabled then 2.5 else 0,
	}
	local actions = { v }

	local len = if cartPricing.showCartOfferUi then #cartPricing.cartPricingOffers else 0

	local children = React.useMemo(function()
		local children = {}
		for i, postPurchaseAction in postPurchaseActions do
			children[postPurchaseAction.actionKey] = React.createElement(Checkbox, {
				LayoutOrder = len + i,
				size = "XSmall",
				label = postPurchaseAction.label,
				isChecked = postPurchaseAction.isActionSelected,
				isDisabled = buyItemDisabled,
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
	end, { postPurchaseActions, buyItemDisabled, len })

	local clone = table.clone(cartPricingOfferCheckboxes)
	for k, child in pairs(children) do
		clone[k] = child
	end

	local postPurchaseActions2
	if next(clone) then
		postPurchaseActions2 = React.createElement(
			View,
			{ tag = "col gap-medium size-full-0 auto-y", LayoutOrder = 3 },
			clone
		)
	end

	local savingsSummary = cartPricing.cartPricingSavingsSummary
	if props.product.itemPrice and props.product.itemPrice.savingsSummaryOverride then
		savingsSummary = props.product.itemPrice.savingsSummaryOverride
	end

	local element = React.createElement(ProductDetailsContainer, {
		purchaseModalType = props.purchaseModalType,
		product = product,
		isCompact = isCompact,
		model = product.model,
		priceSuffix = perMonth,
		hideProductDetails = props.purchaseModalType == UnifiedPurchaseModalTypeEnum.MultiItem,
		hideDiscountSummary = props.isCartPricingLoading,
		savingsSummary = savingsSummary,
		manageRecommendationsMenu = if FFlagPurchasePromptVLOPAppUpsellSettingsEntryPoint
			then getManageRecommendationsMenuProps(manageRecommendationsMenuViewModel) -- inferred equivalent call
			else nil,
	})

	local createElement = React.createElement
	local root = Dialog.Root
	local props2 = {
		size = DialogSize.Medium,
		onClose = props.buttons.cancelPurchaseActivated,
		ref = ref,
		disablePortal = false,
	}
	local dialogTitle = React.createElement(Dialog.Title, { text = text })
	local reactCreateElement = React.createElement
	local content = Dialog.Content
	local createElement2 = React.createElement
	local props3 = { tag = "col align-x-center align-y-top gap-medium size-full-0 auto-y" }

	local productDetailsContainer = element or React.createElement(
		View,
		{ tag = "col align-x-center align-y-center gap-medium size-full-0", LayoutOrder = 1 },
		{
			ProductDetails = if props.purchaseModalType == UnifiedPurchaseModalTypeEnum.MultiItem
				then React.createElement(PriceSummary, {
					amount = product.itemRobuxCost,
					itemPrice = product.itemPrice,
				})
				else React.createElement(UnifiedProductDetails, {
					isPortrait = false,
					isCompact = isCompact,
					itemIcon = product.itemIcon,
					itemName = product.itemName,
					itemRobuxCost = product.itemRobuxCost,
					itemPrice = product.itemPrice,
					model = product.model,
					priceSuffix = perMonth,
				}),
		}
	)
	local cartPricingLoading = React.createElement(CartPricingLoading, {
		isLoading = props.isCartPricingLoading,
	})

	local createElement3 = React.createElement

	local props4 = {
		LayoutOrder = 3,
		tag = "col align-x-center align-y-center gap-medium size-full-0 auto-y padding-x-xsmall padding-bottom-xxlarge padding-top-small",
	}
	local children2

	if GetFFlagIAPExperienceEnableMultiDisplayUpsell() then
		children2 = {}
		for layoutOrder, product2 in ipairs(props.upsellSuggestions) do
			children2["UpsellPackage" .. tostring(layoutOrder)] = React.createElement(UpsellProductDetails, {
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
		children2 = {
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

	local children3 = {
		ProductDetailsContainer = productDetailsContainer,
		CartPricingLoading = cartPricingLoading,
		PostPurchaseActions = postPurchaseActions2,
		UpsellSuggestions = createElement3(View, props4, children2),
	}
	local children4 = {
		ContentView = createElement2(View, props3, children3),
	}
	local children5 = {
		DialogTitle = dialogTitle,
		DialogContent = reactCreateElement(content, nil, children4),

		DialogActions = if onRobloxPlusButtonActivated
			then React.createElement(ButtonGroup, {
				LayoutOrder = 4,
				orientation = Orientation.Vertical,
				buttons = {
					v,
					{
						text = localization.GetTenPercentOff,
						variant = ButtonVariant.Standard,
						onActivated = onRobloxPlusButtonActivated,
						isDisabled = v.isDisabled,
						icon = Enums.IconName.RobloxPlus,
					},
				},
			})
			else React.createElement(Dialog.Actions, {
				LayoutOrder = 4,
				orientation = Orientation.Horizontal,
				actions = actions,
			}),
		DisclosureTerms = React.createElement(
			View,
			{ LayoutOrder = 5, tag = "row wrap align-x-center align-y-center gap-xxsmall size-full-0 auto-y" },
			{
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
					Text = text2,
					tag = "auto-xy text-body content-default text-align-x-left content-muted text-caption-small",
					onActivated = props.termsOfUseActivated,
				}),
				AfterText = React.createElement(Text, {
					LayoutOrder = 4,
					Text = parts[2],
					tag = "auto-xy text-body content-default text-align-x-left content-muted text-caption-small",
				}),
			}
		),
	}
	return createElement(root, props2, children5)
end

local function UnifiedRobuxUpsellModalV2Container(props)
	return React.createElement(
		LocalizationProvider,
		{
			localization = Localization.new(LocalizationService.RobloxLocaleId),
		},
		{
			UnifiedRobuxUpsellModalV2 = React.createElement(UnifiedRobuxUpsellModalV2, props),
		}
	)
end

return UnifiedRobuxUpsellModalV2Container