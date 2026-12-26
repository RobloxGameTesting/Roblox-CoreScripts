local function parseEligibleOffers(eligibleOffers)
	assert(type(eligibleOffers) == "table", "Expected EligibleOffers to be a table")
	local eligibleOffers2 = {}
	for _, eligibleOffer in ipairs(eligibleOffers) do
		assert(type(eligibleOffer) == "table", "Expected each EligibleOffer to be a table")

		table.insert(eligibleOffers2, {
			Duration = tonumber(eligibleOffer.Duration) or 0,
			OfferType = tostring(eligibleOffer.OfferType or ""),
			PeriodType = tostring(eligibleOffer.PeriodType or ""),
		})
	end
	return eligibleOffers2
end

local function parseRobloxSubscriptionDiscounts(discounts)
	if type(discounts) ~= "table" then
		return nil
	end
	local result = {}
	for _, discount in ipairs(discounts) do
		if type(discount) == "table" then
			table.insert(result, {
				DiscountPercent = tonumber(discount.DiscountPercent) or 0,
				PeriodIndex = tonumber(discount.PeriodIndex) or 0,
				TierId = tostring(discount.TierId or ""),
			})
		end
	end
	return result
end

local function parseFeatureConfig(featureConfig)
	assert(type(featureConfig) == "table", "Expected FeatureConfig to be a table")

	return {
		IsRobuxTransferEnabled = featureConfig.IsRobuxTransferEnabled == true,
		IsTradingEnabled = featureConfig.IsTradingEnabled == true,
		IsUgcPublishingEnabled = featureConfig.IsUgcPublishingEnabled == true,
		VirtualTransactionDiscounts = parseRobloxSubscriptionDiscounts(featureConfig.VirtualTransactionDiscounts),
		PrivateServerDiscounts = parseRobloxSubscriptionDiscounts(featureConfig.PrivateServerDiscounts),
	}
end

local function parseRobloxSubscriptionProductDetails(robloxSubscriptionProductDetails) -- 1 equivalent call inferred from this helper
	assert(type(robloxSubscriptionProductDetails) == "table", "Expected RobloxSubscriptionProductDetails to be a table")
	return {
		FeatureConfig = parseFeatureConfig(robloxSubscriptionProductDetails.FeatureConfig),
	}
end

local function parseProductTypeDetails(productTypeDetails) -- 1 equivalent call inferred from this helper
	assert(type(productTypeDetails) == "table", "Expected ProductTypeDetails to be a table")
	return {
		RobloxSubscriptionProductDetails = parseRobloxSubscriptionProductDetails(productTypeDetails.RobloxSubscriptionProductDetails), -- inferred equivalent call
	}
end

local function parseLocalizedPrice(localizedPrice)
	assert(type(localizedPrice) == "table", "Expected LocalizedPrice to be a table")
	return {
		CurrencyCode = tostring(localizedPrice.CurrencyCode or ""),
		Nanos = tonumber(localizedPrice.Nanos) or 0,
		Units = tonumber(localizedPrice.Units) or 0,
	}
end

local function parseProductKey(productKey)
	if type(productKey) ~= "table" then
		return { Id = "", Type = "" }
	end
	return {
		Id = tostring(productKey.Id or ""),
		Type = tostring(productKey.Type or ""),
	}
end

local function parseEligibleOffersFromRest(eligibleOffers)
	if type(eligibleOffers) ~= "table" then
		return {}
	end
	local result = {}
	for _, eligibleOffer in ipairs(eligibleOffers) do
		if type(eligibleOffer) == "table" then
			local freeTrialOffer
			if type(eligibleOffer.freeTrialOffer) == "table" then
				freeTrialOffer = eligibleOffer.freeTrialOffer
			end
			table.insert(result, {
				Duration = tonumber(freeTrialOffer and freeTrialOffer.duration) or 0,
				OfferType = tostring(eligibleOffer.offerType or ""),
				PeriodType = tostring(freeTrialOffer and freeTrialOffer.periodType or ""),
			})
		end
	end
	return result
end

local function parseDiscountsFromRest(discounts)
	if type(discounts) ~= "table" then
		return nil
	end
	local result = {}
	for _, discount in ipairs(discounts) do
		if type(discount) == "table" then
			table.insert(result, {
				DiscountPercent = tonumber(discount.discountPercent) or 0,
				PeriodIndex = tonumber(discount.periodIndex) or 0,
				TierId = tostring(discount.tierId or ""),
			})
		end
	end
	return result
end

local function parseFeatureConfigFromRest(featureConfig)
	local featureConfig2 = if type(featureConfig) == "table" then featureConfig else {}
	return {
		IsRobuxTransferEnabled = featureConfig2.isRobuxTransferEnabled == true,
		IsTradingEnabled = featureConfig2.isTradingEnabled == true,
		IsUgcPublishingEnabled = featureConfig2.isUgcPublishingEnabled == true,
		VirtualTransactionDiscounts = parseDiscountsFromRest(featureConfig2.virtualTransactionDiscounts),
		PrivateServerDiscounts = parseDiscountsFromRest(featureConfig2.privateServerDiscounts),
	}
end

local function parseLocalizedPriceFromRest(localizedPrice)
	local localizedPrice2 = if type(localizedPrice) == "table" then localizedPrice else {}
	return {
		CurrencyCode = tostring(localizedPrice2.currencyCode or ""),
		Nanos = tonumber(localizedPrice2.nanos) or 0,
		Units = tonumber(localizedPrice2.units) or 0,
	}
end

local function parseProductKeyFromRest(productKey)
	if type(productKey) ~= "table" then
		return { Id = "", Type = "" }
	end
	return {
		Id = tostring(productKey.id or ""),
		Type = tostring(productKey.type or ""),
	}
end

local GetRobloxSubscriptionProductsModel = {}

function GetRobloxSubscriptionProductsModel.new(p)
	return p
end

function GetRobloxSubscriptionProductsModel.format(list)
	assert(type(list) == "table", "Expected products response to be a table")
	local getRobloxSubscriptionProductsModels = {}
	for _, item in ipairs(list) do
		if type(item) == "table" then
			assert(type(item.PeriodType) == "string" and item.PeriodType ~= "", "Missing or invalid PeriodType")
			local v = {
				EligibleOffers = parseEligibleOffers(item.EligibleOffers),
				LocalizedPrice = parseLocalizedPrice(item.LocalizedPrice),
				LocalizedPriceDisplayString = type(item.LocalizedPriceDisplayString) == "string"
					and item.LocalizedPriceDisplayString
					or nil,

				PeriodType = tostring(item.PeriodType),
				ProductKey = parseProductKey(item.ProductKey),
				ProductTypeDetails = parseProductTypeDetails(item.ProductTypeDetails), -- inferred equivalent call
			}
			table.insert(getRobloxSubscriptionProductsModels, GetRobloxSubscriptionProductsModel.new(v))
		else
			error("Expected each product to be a table")
		end
	end
	return getRobloxSubscriptionProductsModels
end

function GetRobloxSubscriptionProductsModel.formatFromRest(p)
	assert(type(p) == "table", "Expected products response to be a table")
	local products = p.products
	if type(products) ~= "table" then
		return {}
	end
	local getRobloxSubscriptionProductsModels = {}
	for _, product in ipairs(products) do
		if type(product) == "table" and type(product.periodType) == "string" and product.periodType ~= "" then
			local featureConfig = product.productTypeDetails
				and product.productTypeDetails.robloxSubscriptionProductDetails
				and product.productTypeDetails.robloxSubscriptionProductDetails.featureConfig
			local v = {
				EligibleOffers = parseEligibleOffersFromRest(product.eligibleOffers),
				LocalizedPrice = parseLocalizedPriceFromRest(product.localizedPrice),
				LocalizedPriceDisplayString = type(product.localizedPriceDisplayString) == "string"
					and product.localizedPriceDisplayString
					or nil,

				PeriodType = tostring(product.periodType),
				ProductKey = parseProductKeyFromRest(product.productKey),
				ProductTypeDetails = {
					RobloxSubscriptionProductDetails = {
						FeatureConfig = parseFeatureConfigFromRest(featureConfig),
					},
				},
			}
			table.insert(getRobloxSubscriptionProductsModels, GetRobloxSubscriptionProductsModel.new(v))
		end
	end
	return getRobloxSubscriptionProductsModels
end

function GetRobloxSubscriptionProductsModel.mock(items)
	local dict = {
		EligibleOffers = {
			{
				Duration = 1,
				OfferType = "FreeTrial",
				PeriodType = "Month",
			},
		},
		LocalizedPrice = { CurrencyCode = "USD", Nanos = 990_000_000, Units = 12 },
		LocalizedPriceDisplayString = "$12.99",
		PeriodType = "Month",

		ProductKey = {
			Id = "8429606799668938154",
			Type = "Blackbird",
		},
		ProductTypeDetails = {
			RobloxSubscriptionProductDetails = {
				FeatureConfig = {
					IsRobuxTransferEnabled = true,
					IsTradingEnabled = true,
					IsUgcPublishingEnabled = true,
					VirtualTransactionDiscounts = {
						{
							DiscountPercent = 1,
							PeriodIndex = 0,
							TierId = "percent_1",
						},
						{
							DiscountPercent = 50,
							PeriodIndex = 2,
							TierId = "percent_50",
						},
					},
					PrivateServerDiscounts = {
						{
							DiscountPercent = 100,
							PeriodIndex = 0,
							TierId = "free",
						},
					},
				},
			},
		},
	}
	if type(items) == "table" then
		for k, item in pairs(items) do
			dict[k] = item
		end
	end
	return GetRobloxSubscriptionProductsModel.new(dict)
end

return GetRobloxSubscriptionProductsModel