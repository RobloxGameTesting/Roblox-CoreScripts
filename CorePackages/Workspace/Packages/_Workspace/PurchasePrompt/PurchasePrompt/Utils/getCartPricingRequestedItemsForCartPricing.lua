local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local types = require(PurchasePrompt.types)
local ProductTypeEnum = types.ProductTypeEnum

local function buildPermanentRowsFromIds(collectibleItemIds)
	local permanentRowsFromIds = table.create(#collectibleItemIds)
	for _, collectibleItemId in collectibleItemIds do
		if type(collectibleItemId) == "string" and collectibleItemId ~= "" then
			table.insert(permanentRowsFromIds, { collectibleItemId = collectibleItemId, isPermanent = true })
		end
	end
	return permanentRowsFromIds
end

local function getCartPricingRequestedItemsForCartPricing(collectibleItemId: string?, data, p)
	if type(data) == "table" and data.kind == ProductTypeEnum.Look then
		local cartPricingRequestedItems = data.cartPricingRequestedItems
		if type(cartPricingRequestedItems) == "table" and #cartPricingRequestedItems > 0 then
			local result = table.create(#cartPricingRequestedItems)
			for _, cartPricingRequestedItem in cartPricingRequestedItems do
				local rentalDays = cartPricingRequestedItem.rentalDays
				local flag = type(rentalDays) == "number" and rentalDays > 0
				table.insert(result, {
					collectibleItemId = cartPricingRequestedItem.collectibleItemId,
					rentalDays = if flag then rentalDays else nil,
					isPermanent = if flag then nil else true,
				})
			end
			return result
		end

		local collectibleItemIds = if type(p) == "table" then p.collectibleItemIds else nil
		if type(collectibleItemIds) == "table" and #collectibleItemIds > 0 then
			local permanentRowsFromIds = buildPermanentRowsFromIds(collectibleItemIds)
			if #permanentRowsFromIds > 0 then
				return permanentRowsFromIds
			end
		end
		return nil
	end

	if collectibleItemId == nil or collectibleItemId == "" then
		return nil
	end

	local v = { collectibleItemId = collectibleItemId }
	if type(data) == "table" and data.kind == ProductTypeEnum.Asset then
		local timedOptionDays = data.timedOptionDays
		if type(timedOptionDays) == "number" and timedOptionDays > 0 then
			v.rentalDays = timedOptionDays
		end
	end
	if v.rentalDays == nil then
		v.isPermanent = true
	end

	return { v }
end

return getCartPricingRequestedItemsForCartPricing