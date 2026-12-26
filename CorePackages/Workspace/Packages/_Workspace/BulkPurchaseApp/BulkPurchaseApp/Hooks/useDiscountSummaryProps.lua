local BulkPurchaseApp = script:FindFirstAncestor("BulkPurchaseApp")
local parent = BulkPurchaseApp.Parent
local React = require(parent.React)

local IAPExperience = require(parent.IAPExperience)
local DiscountType = IAPExperience.DiscountType

local Types = require(BulkPurchaseApp.Store.Types)

local FFlagAXAddOffersToBulkPurchase = require(BulkPurchaseApp.Flags.FFlagAXAddOffersToBulkPurchase)

local function useDiscountSummaryProps(props, priceInRobux: number, p: string?)
	return React.useMemo(function()
		if not props then
			return nil
		end
		local discounts = {}
		for _, discount in props.discounts do
			table.insert(discounts, {
				type = DiscountType[discount.discountCampaign] or DiscountType.Uncategorized,
				amountInRobux = discount.robuxDiscountAmount or 0,
				percent = discount.robuxDiscountPercentage or 0,
				localizedDiscountAttribution = discount.localizedDiscountAttribution,
			})
		end
		return {
			itemPrice = {
				basePriceInRobux = props.originalPrice,
				priceInRobux = priceInRobux,
				discounts = discounts,
			},
			savingsSummary = if FFlagAXAddOffersToBulkPurchase then p else nil,
		}
	end, { props, priceInRobux, p })
end

return useDiscountSummaryProps