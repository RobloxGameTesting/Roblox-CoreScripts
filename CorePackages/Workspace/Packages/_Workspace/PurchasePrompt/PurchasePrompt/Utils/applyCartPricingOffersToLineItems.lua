local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent

local IAPExperience = require(parent.IAPExperience)
local types = require(PurchasePrompt.types)

local function applyCartPricingOffersToLineItems(items, p, items2)
	local set = {}
	for _, item in items2 do
		set[item] = true
	end

	local dict = {}
	local items3 = p.items or {}
	for _, item in items3 do
		local discountInformation = item.discountInformation
		local offerIds = {}
		local discounts = discountInformation and discountInformation.discounts or {}
		for _, discount in discounts do
			local discountId = discount.discountId
			if discountId ~= nil and set[discountId] then
				table.insert(offerIds, discountId)
			end
		end
		if #offerIds > 0 then
			dict[item.collectibleItemId] = {
				offerIds = offerIds,
				priceInRobux = item.priceInRobux,
			}
		end
	end

	local result = {}
	for _, item in items do
		local entry = dict[item.collectibleItemId]
		if entry ~= nil then
			local clone = table.clone(item)
			clone.offerIds = entry.offerIds
			if entry.priceInRobux ~= nil then
				clone.agreedPriceRobux = entry.priceInRobux
			end
			table.insert(result, clone)
		else
			table.insert(result, item)
		end
	end
	return result
end

return applyCartPricingOffersToLineItems