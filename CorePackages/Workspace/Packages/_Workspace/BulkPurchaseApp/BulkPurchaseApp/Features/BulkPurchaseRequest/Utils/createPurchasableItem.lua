local BulkPurchaseApp = script:FindFirstAncestor("BulkPurchaseApp")

local Types = require(BulkPurchaseApp.Store.Types)
local BulkPurchaseRequestItem = require(script.Parent.Parent.BulkPurchaseRequestItem)
local getThumbnailUrl = require(BulkPurchaseApp.Utils.getThumbnailUrl)
local FFlagBulkPurchaseEnablePurchaseOptions = require(BulkPurchaseApp.Flags.FFlagBulkPurchaseEnablePurchaseOptions)
local FFlagBulkPurchaseUsesPurchaseOptionDiscount = require(BulkPurchaseApp.Flags.FFlagBulkPurchaseUsesPurchaseOptionDiscount)

local function getTimedOptionDays(purchaseOptions): number?
	for _, purchaseOption in purchaseOptions do
		if purchaseOption.purchaseOptionType == "timedOption" and purchaseOption.durationInSeconds then
			local days = math.floor(purchaseOption.durationInSeconds / 86400)
			return if days > 0 then days else nil
		end
	end
	return nil
end

local function createPurchasableItem(data)
	local timedOptionDays
	if FFlagBulkPurchaseEnablePurchaseOptions and data.purchaseOptions then
		timedOptionDays = getTimedOptionDays(data.purchaseOptions)
	end

	local priceRobux = data.priceRobux
	local originalPrice
	if FFlagBulkPurchaseUsesPurchaseOptionDiscount then
		if data.purchaseOptions then
			local purchaseOption = data.purchaseOptions[1]
			if purchaseOption then
				if purchaseOption.priceRobux ~= nil then
					priceRobux = purchaseOption.priceRobux
				end
				if purchaseOption.discountInformation then
					originalPrice = purchaseOption.discountInformation.originalPrice
				end
			end
		end
	else
		originalPrice = data.discountInformation and data.discountInformation.originalPrice
	end

	return {
		id = data.id,
		cost = priceRobux,
		name = data.name,
		image = getThumbnailUrl(data.id, data.type),
		originalPrice = originalPrice,
		timedOptionDays = timedOptionDays,
	}
end

return createPurchasableItem