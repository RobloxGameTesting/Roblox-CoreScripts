local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent

local React = require(parent3.React)

local Foundation = require(parent3.Foundation)
local Text = Foundation.Text
local View = Foundation.View
local Divider = Foundation.Divider

local Localization = require(parent3.Localization)
local useLocalization = Localization.Hooks.useLocalization
local useRobuxText = require(parent2.Generic.Hooks.useRobuxText)
local usePlaceholderLocalization = require(parent2.Generic.Hooks.usePlaceholderLocalization)

local PriceLineItem = require(parent2.Generic.PriceLineItem)
local DiscountRow = require(parent2.Generic.DiscountRow)

local FFlagUnifiedPurchaseFlowMarketplaceUIImprovements = require(parent2.Parent.SharedFlags).FFlagUnifiedPurchaseFlowMarketplaceUIImprovements
local PricingTypes = require(parent2.ProductPurchase.PricingTypes)
local defineFastFlag = game:DefineFastFlag("PriceSummaryV2UseLocalizedBreakdown", false)

local function shouldShowPriceBreakdown(itemPrice): boolean -- 1 equivalent call inferred from this helper
	if not itemPrice then
		return false
	end

	local basePriceInRobux = itemPrice.basePriceInRobux
	local priceInRobux = itemPrice.priceInRobux

	return typeof(basePriceInRobux) == "number" and typeof(priceInRobux) == "number" and basePriceInRobux > priceInRobux
end

local function PriceSummaryV2(props)
	local itemPrice = props.itemPrice
	local v = if itemPrice then itemPrice.priceInRobux else props.amount
	local result = shouldShowPriceBreakdown(itemPrice) -- inferred equivalent call
	local localization = useLocalization({
		Total = "Feature.Catalog.Label.TotalUnformatted",
		TotalPrice = FFlagUnifiedPurchaseFlowMarketplaceUIImprovements
			and "IAPExperience.PurchasePrompt.Label.TotalPriceV2"
			or nil,
	})

	local localization2 = usePlaceholderLocalization({
		SubtotalLabel = if props.subtotalItemCount
			then {
				"IAPExperience.PurchasePrompt.Label.SubtotalWithItemCount",
				itemCount = props.subtotalItemCount,
			}
			else "IAPExperience.PurchasePrompt.Label.Subtotal",
		TotalLabel = "IAPExperience.PurchasePrompt.Label.Total",
	})

	if defineFastFlag then
		localization2 = useLocalization({
			SubtotalLabel = if props.subtotalItemCount
				then {
					"IAPExperience.PurchasePrompt.Label.SubtotalWithItemCount",
					itemCount = props.subtotalItemCount,
				}
				else "IAPExperience.PurchasePrompt.Label.Subtotal",
			TotalLabel = "IAPExperience.PurchasePrompt.Label.Total",
		})
	end

	local v2 = if result and itemPrice then itemPrice.basePriceInRobux else v or 0
	local robuxText = useRobuxText(v)
	local amount = useRobuxText(v2 or 0)

	if result and itemPrice then
		local children = {}
		local layoutOrder = 1

		children.SubtotalRow = React.createElement(PriceLineItem, {
			label = localization2.SubtotalLabel,
			amount = amount,
			LayoutOrder = layoutOrder,
		})
		layoutOrder += 1

		for i, discount in ipairs(itemPrice.discounts) do
			if discount.amountInRobux > 0 then
				children["DiscountRow_" .. tostring(i)] = React.createElement(DiscountRow, {
					discount = discount,
					label = discount.localizedDiscountAttribution,
					LayoutOrder = layoutOrder,
				})
				layoutOrder += 1
			end
		end

		children.BreakdownDivider = React.createElement(View, {
			LayoutOrder = layoutOrder,
			tag = "col size-full-0 auto-y shrink-0 self-stretch padding-top-small",
		}, {
			Line = React.createElement(Divider, { tag = "size-full-0 auto-y" }),
		})

		layoutOrder += 1

		children.TotalRow = React.createElement(PriceLineItem, {
			label = localization2.TotalLabel,
			amount = robuxText,
			textStyle = "text-title-medium",
			tag = "row size-full-0 auto-y align-y-center padding-x-xsmall padding-y-xsmall",
			LayoutOrder = layoutOrder,
		})

		return React.createElement(
			View,
			{
				tag = "size-full-0 auto-y padding-left-xxsmall padding-right-xxsmall padding-top-small padding-bottom-xsmall",
			},
			{
				BorderContainer = React.createElement(
					View,
					{
						tag = "col size-full-0 auto-y shrink-0 radius-medium padding-x-large padding-y-small stroke-default gap-xsmall",
					},
					children
				),
			}
		)
	end

	return React.createElement(
		View,
		{ tag = "size-full-1300 padding-left-xxsmall padding-right-xxsmall padding-top-small padding-bottom-large" },
		{
			BorderContainer = React.createElement(
				View,
				{
					tag = "auto-xy align-y-center align-x-center radius-medium padding-x-large row stroke-default padding-y-xsmall",
				},
				{
					LeftSide = React.createElement(View, {
						LayoutOrder = 1,
						tag = "row gap-small align-y-center align-x-start padding-y-xsmall",
						Size = UDim2.new(0.5, 0, 0, 0),
					}, {
						RobuxAmount = React.createElement(Text, {
							LayoutOrder = 1,
							Text = if FFlagUnifiedPurchaseFlowMarketplaceUIImprovements
								then localization.TotalPrice
								else localization.Total,
							tag = FFlagUnifiedPurchaseFlowMarketplaceUIImprovements
								and "auto-xy text-title-medium content-default text-align-x-left padding-y-xsmall"
								or "auto-xy text-label-medium content-default text-align-x-left padding-y-xsmall",
						}),
					}),

					RightSide = React.createElement(View, {
						LayoutOrder = 2,
						tag = "row align-y-center align-x-right gap-large padding-y-xsmall",
						Size = UDim2.new(0.5, 0, 0, 0),
					}, {
						RobuxPrice = if FFlagUnifiedPurchaseFlowMarketplaceUIImprovements
							then React.createElement(Text, {
								LayoutOrder = 2,
								Text = robuxText,
								tag = "auto-xy text-title-medium content-emphasis text-align-x-right padding-y-xsmall",
								RichText = true,
							})
							else React.createElement(Text, {
								LayoutOrder = 2,
								Text = robuxText,
								tag = "auto-xy text-label-medium content-emphasis text-align-x-right padding-y-xsmall",
							}),
					}),
				}
			),
		}
	)
end

return PriceSummaryV2