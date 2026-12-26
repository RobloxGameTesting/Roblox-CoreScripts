local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local DeveloperProduct = require(parent.DataHydration.DeveloperProduct)

local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local MonetizationPageView = require(script.Parent.MonetizationPageView)

local v = {
	formatDefaultProductName = function(productId: number)
		return (string.gsub(LocalizationStrings.MONETIZATION_DEFAULT_PRODUCT_NAME, "{PRODUCT_ID}", tostring(productId)))
	end,
	priceUnavailable = LocalizationStrings.MONETIZATION_PRICE_UNAVAILABLE,
	productType = LocalizationStrings.AGENT_DEV_PRODUCT_TITLE,
	onSale = LocalizationStrings.MONETIZATION_ON_SALE,
	offSale = LocalizationStrings.MONETIZATION_OFF_SALE,
}

local function hasEnabledFeature(developerProduct, p: string): boolean -- 1 equivalent call inferred from this helper
	local priceInformation = developerProduct.priceInformation
	if priceInformation == nil then
		return false
	end
	local enabledFeatures = priceInformation.enabledFeatures
	if enabledFeatures == nil then
		return false
	end
	for _, enabledFeature in enabledFeatures do
		if enabledFeature == p then
			return true
		end
	end
	return false
end

local function mapProduct(developerProduct, data)
	local defaultPriceInRobux
	if developerProduct.priceInformation ~= nil then
		defaultPriceInRobux = developerProduct.priceInformation.defaultPriceInRobux
	end

	return {
		id = tostring(developerProduct.productId),
		name = developerProduct.name or data.formatDefaultProductName(developerProduct.productId),
		price = if defaultPriceInRobux ~= nil then tostring(defaultPriceInRobux) else data.priceUnavailable,
		priceInRobux = defaultPriceInRobux,
		isForSale = developerProduct.isForSale == true,
		isManagedPricingEnabled = developerProduct.isManagedPricingEnabled,
		isArchived = developerProduct.isArchived,
		isImmutable = developerProduct.isImmutable,
		isInActivePriceOptimizationExperiment = hasEnabledFeature(developerProduct, "PriceOptimization"), -- inferred equivalent call
		kind = data.productType,
		saleStatus = if developerProduct.isForSale == true then data.onSale else data.offSale,
		image =
			if developerProduct.iconImageAssetId ~= nil then `rbxassetid://{developerProduct.iconImageAssetId}` else nil,
		description = developerProduct.description or "",
	}
end

local function mapDeveloperProductsToMonetizationProducts(p, p2)
	local mappedProducts = {}
	if p == nil then
		return mappedProducts
	end

	for _, developerProduct in p.developerProducts do
		table.insert(mappedProducts, mapProduct(developerProduct, p2 or v))
	end

	return mappedProducts
end

return mapDeveloperProductsToMonetizationProducts