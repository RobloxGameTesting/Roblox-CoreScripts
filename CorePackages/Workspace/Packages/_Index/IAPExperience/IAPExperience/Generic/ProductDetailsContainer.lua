local IAPExperience = script:FindFirstAncestor("IAPExperience")
local parent = IAPExperience.Parent

local React = require(parent.React)

local Foundation = require(parent.Foundation)
local View = Foundation.View

local UnifiedProductDetails = require(IAPExperience.Generic.UnifiedProductDetails)
local PriceSummaryV2 = require(IAPExperience.Generic.PriceSummaryV2)
local DiscountSummary = require(IAPExperience.Generic.DiscountSummary)
local multiItemPriceShowsDiscountAccordion = require(IAPExperience.Generic.multiItemPriceShowsDiscountAccordion)

local ManageRecommendationsMenuView = require(IAPExperience.Generic.ManageRecommendationsMenu.ManageRecommendationsMenuView)

local UnifiedPurchaseModalTypeEnum = require(IAPExperience.Enums.UnifiedPurchaseModalTypeEnum)
local PricingTypes = require(IAPExperience.ProductPurchase.PricingTypes)
local VirtualItemBadgeType = require(IAPExperience.Enums.VirtualItemBadgeType)

local FFlagLuaAppsEnablePromptVIPServerPurchase = require(parent.SharedFlags).FFlagLuaAppsEnablePromptVIPServerPurchase

local FFlagPurchasePromptVLOPUpsellSettingsEntryPoint = require(IAPExperience.Flags.FFlagPurchasePromptVLOPUpsellSettingsEntryPoint)

local FFlagPurchasePromptVLOPAppUpsellSettingsEntryPoint = require(IAPExperience.Flags.FFlagPurchasePromptVLOPAppUpsellSettingsEntryPoint)

local function itemPriceHasDiscountBreakdown(itemPrice): boolean -- 1 equivalent call inferred from this helper
	if not itemPrice then
		return false
	end

	local basePriceInRobux = itemPrice.basePriceInRobux
	local priceInRobux = itemPrice.priceInRobux

	return typeof(basePriceInRobux) == "number" and typeof(priceInRobux) == "number" and basePriceInRobux > priceInRobux
end

local function withManageRecommendationsMenu(details, props, layoutOrder: number?)
	if not props then
		return details
	end
	return React.createElement(View, {
		tag = "size-full-0 auto-y",
		LayoutOrder = layoutOrder,
	}, {
		Details = React.createElement(
			View,
			{ tag = "size-full-0 auto-y padding-right-xxlarge" },
			{ Details = details }
		),
		ManageRecommendationsMenu = React.createElement(
			View,
			{ tag = "position-top-right anchor-top-right auto-xy", ZIndex = 2 },
			{
				Menu = React.createElement(ManageRecommendationsMenuView, props),
			}
		),
	})
end

local function ProductDetailsContainer(props)
	local itemPrice = props.product and props.product.itemPrice
	local itemPriceHasDiscountBreakdown2 = itemPriceHasDiscountBreakdown(itemPrice) -- inferred equivalent call
	local result = multiItemPriceShowsDiscountAccordion(itemPrice)
	local udim = UDim2.new(1, 0, 0, 100)

	if props.purchaseModalType == UnifiedPurchaseModalTypeEnum.MultiItem then
		if multiItemPriceShowsDiscountAccordion(itemPrice) then
			local element = React.createElement(
				View,
				{ tag = "col align-x-center align-y-top gap-medium size-full-0 auto-y" },
				{
					Details = if props.hideProductDetails
						then nil
						else React.createElement(UnifiedProductDetails, {
							layoutOrder = 1,
							isPortrait = false,
							isCompact = props.isCompact,
							itemIcon = props.product.itemIcon,
							itemName = props.product.itemName,
							itemRobuxCost = itemPrice.priceInRobux,
							itemPrice = itemPrice,
							model = props.product.model,
							subtitleView = props.subtitleView,
							itemDisplayPrice = props.product.itemDisplayPrice,
							isLoading = props.isLoading,
							priceSuffix = props.priceSuffix,
							includePriceSuffixOnOriginal = if FFlagLuaAppsEnablePromptVIPServerPurchase
								then props.includePriceSuffixOnOriginal
								else nil,

							priceText = if FFlagLuaAppsEnablePromptVIPServerPurchase then props.priceText else nil,
						}),
					DiscountSummary = React.createElement(View, {
						tag = "size-full-0 auto-y padding-xxsmall",
						LayoutOrder = 2,
						Visible = not props.hideDiscountSummary,
					}, {
						Discount = React.createElement(DiscountSummary, {
							itemPrice = itemPrice,
							savingsSummary = props.savingsSummary,
						}),
					}),
				}
			)
			if
				FFlagPurchasePromptVLOPUpsellSettingsEntryPoint
				or FFlagPurchasePromptVLOPAppUpsellSettingsEntryPoint
			then
				return (withManageRecommendationsMenu(element, props.manageRecommendationsMenu))
			end
			return element
		end

		if itemPriceHasDiscountBreakdown2 then
			local element = React.createElement(View, {
				tag = "col align-x-center align-y-top size-full-0",
				Size = udim,
			}, {
				Summary = React.createElement(PriceSummaryV2, {
					amount = props.product.itemRobuxCost,
					itemPrice = itemPrice,
					subtotalItemCount = props.subtotalItemCount,
				}),
			})
			if
				FFlagPurchasePromptVLOPUpsellSettingsEntryPoint
				or FFlagPurchasePromptVLOPAppUpsellSettingsEntryPoint
			then
				return (withManageRecommendationsMenu(element, props.manageRecommendationsMenu))
			end
			return element
		end

		local element = React.createElement(PriceSummaryV2, {
			amount = props.product.itemRobuxCost,
			itemPrice = itemPrice,
			subtotalItemCount = props.subtotalItemCount,
		})
		if FFlagPurchasePromptVLOPUpsellSettingsEntryPoint or FFlagPurchasePromptVLOPAppUpsellSettingsEntryPoint then
			return (withManageRecommendationsMenu(element, props.manageRecommendationsMenu))
		end
		return element
	end

	local discountSummary
	if itemPrice and result then
		discountSummary = React.createElement(View, {
			tag = "size-full-0 auto-y padding-xxsmall",
			LayoutOrder = 2,
			Visible = not props.hideDiscountSummary,
		}, {
			Discount = React.createElement(DiscountSummary, {
				itemPrice = itemPrice,
				savingsSummary = props.savingsSummary,
			}),
		})
	end

	if not itemPriceHasDiscountBreakdown2 then
		discountSummary = nil
	end

	local element = React.createElement(UnifiedProductDetails, {
		layoutOrder = 1,
		isPortrait = false,
		isCompact = props.isCompact,
		itemIcon = props.product.itemIcon,
		itemName = props.product.itemName,
		itemRobuxCost = props.product.itemRobuxCost,
		itemPrice = itemPrice,
		model = props.product.model,
		subtitleView = props.subtitleView,
		itemDisplayPrice = props.product.itemDisplayPrice,
		isLoading = props.isLoading,
		priceSuffix = props.priceSuffix,
		includePriceSuffixOnOriginal =
			if FFlagLuaAppsEnablePromptVIPServerPurchase then props.includePriceSuffixOnOriginal else nil,

		priceText = if FFlagLuaAppsEnablePromptVIPServerPurchase then props.priceText else nil,
	})

	return React.createElement(View, {
		tag = "col align-x-center align-y-top gap-medium size-full-0 auto-y",

		Size = if result then udim else nil,
	}, {
		Details = if FFlagPurchasePromptVLOPUpsellSettingsEntryPoint or FFlagPurchasePromptVLOPAppUpsellSettingsEntryPoint
			then withManageRecommendationsMenu(element, props.manageRecommendationsMenu, 1)
			else element,

		DiscountSummary = discountSummary,
	})
end

return ProductDetailsContainer