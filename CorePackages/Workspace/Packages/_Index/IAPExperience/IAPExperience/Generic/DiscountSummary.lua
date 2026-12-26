local IAPExperience = script:FindFirstAncestor("IAPExperience")
local parent = IAPExperience.Parent

local React = require(parent.React)

local Foundation = require(parent.Foundation)
local Accordion = Foundation.Accordion
local View = Foundation.View
local Divider = Foundation.Divider
local formatNumber = require(IAPExperience.Utility.formatNumber)

local LocalizationService = game:GetService("LocalizationService")
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useRobuxText = require(IAPExperience.Generic.Hooks.useRobuxText)
local useDiscountAccordionConfig = require(IAPExperience.Generic.Hooks.useDiscountAccordionConfig)

local PricingTypes = require(IAPExperience.ProductPurchase.PricingTypes)

local DiscountType = PricingTypes.DiscountType
local DiscountRow = require(IAPExperience.Generic.DiscountRow)
local PriceLineItem = require(IAPExperience.Generic.PriceLineItem)

local FFlagDiscountSummaryFullWidthHover = require(IAPExperience.Flags.FFlagDiscountSummaryFullWidthHover)

local robuxIcon = utf8.char(57346)

local function DiscountSummary(props)
	local itemPrice = props.itemPrice
	local robloxLocaleId = LocalizationService.RobloxLocaleId

	local discounts = itemPrice.discounts
	local amount = useRobuxText(itemPrice.basePriceInRobux)
	local amount2 = useRobuxText(itemPrice.priceInRobux)

	local v, v2 = React.useMemo(function()
		local sum = 0
		local children = {}
		for i, discount in ipairs(discounts) do
			if discount.amountInRobux > 0 then
				sum += discount.amountInRobux
				children["DiscountRow_" .. tostring(i)] = React.createElement(DiscountRow, {
					discount = discount,
					label = discount.localizedDiscountAttribution,
					LayoutOrder = i + 1,
				})
			end
		end
		return sum, children
	end, { discounts })

	local localization = useLocalization({
		Subtotal = "IAPExperience.PurchasePrompt.Label.Subtotal",
		Total = "IAPExperience.PurchasePrompt.Label.Total",
		BlackbirdSummary = {
			"IAPExperience.PurchasePrompt.Label.BlackbirdSummary",
			robuxIcon = robuxIcon,
			savingsAmount = formatNumber(robloxLocaleId, v),
		},
	})

	local hasSubscriptionDiscount = React.useMemo(function(): boolean
		for _, discount in ipairs(discounts) do
			if
				discount.type == DiscountType.BlackbirdSubscription
				or discount.type == DiscountType.RobloxPlusSubscription
			then
				return true
			end
		end
		return false
	end, { discounts })

	local discountAccordionConfig = useDiscountAccordionConfig({
		itemPrice = itemPrice,
		hasSubscriptionDiscount = hasSubscriptionDiscount,
		blackbirdSummaryText = localization.BlackbirdSummary,
		savingsSummary = props.savingsSummary,
	})
	local showAccordion = discountAccordionConfig.showAccordion
	local accordionHeaderText = discountAccordionConfig.accordionHeaderText
	local accordionLeadingIcon = discountAccordionConfig.accordionLeadingIcon

	local children = React.useMemo(function()
		local result = {
			SubtotalRow = React.createElement(PriceLineItem, {
				label = localization.Subtotal,
				amount = amount,
				LayoutOrder = 1,
			}),
		}
		for k, v in pairs(v2) do
			result[k] = v
		end
		return result
	end, { localization.Subtotal, amount, v2 })

	if not showAccordion then
		return nil
	end

	return React.createElement(View, {
		tag = {
			["size-full-0 auto-y stroke-default radius-medium"] = true,
			["padding-x-small"] = not FFlagDiscountSummaryFullWidthHover,
		},
	}, {
		AccordionContent = React.createElement(Accordion.Root, {
			width = UDim.new(1, 0),
			size = "Small",
			isContained = FFlagDiscountSummaryFullWidthHover,
		}, {
			SavingsItem = React.createElement(
				Accordion.Item,
				{
					leadingIcon = accordionLeadingIcon,
					text = accordionHeaderText,
					id = "discount",
					isExpanded = false,
					hasDivider = false,
					LayoutOrder = 1,
				},
				React.createElement(
					View,
					{ tag = "col gap-xsmall size-full-0 auto-y" },
					{
						BreakdownSection = React.createElement(
							View,
							{ LayoutOrder = 1, tag = "col gap-xsmall size-full-0 auto-y padding-y-xsmall" },
							children
						),
						BreakdownDivider = React.createElement(Divider, { LayoutOrder = 2 }),
						TotalRow = React.createElement(PriceLineItem, {
							label = localization.Total,
							amount = amount2,
							textStyle = "text-caption-medium",
							tag = "row size-full-0 auto-y align-y-center padding-x-xsmall padding-top-small",
							LayoutOrder = 3,
						}),
					}
				)
			),
		}),
	})
end

return DiscountSummary