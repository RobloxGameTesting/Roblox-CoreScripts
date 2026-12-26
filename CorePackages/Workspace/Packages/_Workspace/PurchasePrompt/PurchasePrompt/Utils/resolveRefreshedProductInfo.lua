local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local mapCatalogDiscountInfoToPriceDiscountDetails = require(PurchasePrompt.Utils.mapCatalogDiscountInfoToPriceDiscountDetails)

local function resolveRefreshedProductInfo(data, p, collectibleItemInstanceId: string?, days: number?)
	if collectibleItemInstanceId and collectibleItemInstanceId ~= "" then
		local price
		if p ~= nil and p.data ~= nil then
			for _, v in ipairs(p.data) do
				if v.collectibleItemInstanceId == collectibleItemInstanceId then
					price = v.price
					break
				end
			end
		end
		if price == nil and data ~= nil then
			price = data.lowestResalePrice
		end
		if price then
			return {
				refreshedExpectedPrice = price,
				PriceInRobux = price,
				UserBasePriceInRobux = nil,
				PriceDiscountDetails = nil,
			}
		end
	elseif days and days ~= 0 then
		if data ~= nil and data.timedOptions then
			for _, timedOption in ipairs(data.timedOptions) do
				if timedOption.days == days then
					local price = timedOption.price
					if timedOption.discountInformation and timedOption.discountInformation.originalPrice then
						price = timedOption.discountInformation.originalPrice
					end
					return {
						refreshedExpectedPrice = timedOption.price,
						PriceInRobux = timedOption.price,
						UserBasePriceInRobux = price,
						PriceDiscountDetails = mapCatalogDiscountInfoToPriceDiscountDetails(timedOption.discountInformation),
					}
				end
			end
		end
	elseif data ~= nil then
		return { refreshedExpectedPrice = data.price }
	end

	return nil
end

return resolveRefreshedProductInfo