local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local DeveloperProduct = require(parent.DataHydration.DeveloperProduct)
local DeveloperSubscription = require(parent.DataHydration.DeveloperSubscription)
local GamePassConfig = require(parent.DataHydration.GamePassConfig)

local FFlagBuildExperienceMonetizationKindRegionalPricing = require(BuildExperience.Flags.FFlagBuildExperienceMonetizationKindRegionalPricing)
local MonetizationPageView = require(script.Parent.MonetizationPageView)
local mapDeveloperProductsToMonetizationProducts = require(script.Parent.mapDeveloperProductsToMonetizationProducts)

local CurrencyType = DeveloperSubscription.CurrencyType
local ProductStatusType = DeveloperSubscription.ProductStatusType

local function identity(p, id: string): string -- 3 equivalent calls inferred from this helper
	return `{p}:{id}`
end

local function robuxPrice(priceInRobux: number?, priceUnavailable: string): (string, boolean) -- 2 equivalent calls inferred from this helper
	return if priceInRobux ~= nil then tostring(priceInRobux) else priceUnavailable, priceInRobux ~= nil
end

local function mapGamePasses(gamePasses, data, mappedDeveloperProducts)
	if gamePasses == nil then
		return
	end
	for _, gamePass in gamePasses.gamePasses do
		local gamePassId = tostring(gamePass.gamePassId)
		local defaultPriceInRobux
		if gamePass.priceInformation ~= nil then
			defaultPriceInRobux = gamePass.priceInformation.defaultPriceInRobux
		end
		local price, showRobuxIcon = robuxPrice(defaultPriceInRobux, data.priceUnavailable) -- inferred equivalent call
		table.insert(mappedDeveloperProducts, {
			id = gamePassId,
			identity = identity("GamePass", gamePassId), -- inferred equivalent call
			productKind = "GamePass",
			canManage = false,
			name = gamePass.name or data.gamePassType,
			price = price,
			priceInRobux = defaultPriceInRobux,
			showRobuxIcon = showRobuxIcon,
			isForSale = gamePass.isForSale == true,
			isManagedPricingEnabled = if FFlagBuildExperienceMonetizationKindRegionalPricing
				then GamePassConfig.isManagedPricingEnabled(gamePass) == true
				else nil,

			isArchived = gamePass.isArchived,
			kind = data.gamePassType,
			saleStatus = if gamePass.isForSale == true then data.onSale else data.offSale,
			image = if gamePass.iconAssetId ~= nil then `rbxassetid://{gamePass.iconAssetId}` else nil,
			description = gamePass.description or "",
		})
	end
end

local function mapSubscriptions(subscriptions, data, mappedDeveloperProducts)
	if subscriptions == nil then
		return
	end
	for _, developerSubscription in subscriptions.developerSubscriptions do
		local priceInRobux
		if developerSubscription.currencyType == CurrencyType.Robux then
			priceInRobux = developerSubscription.priceInRobux
		end
		local price, showRobuxIcon = robuxPrice(priceInRobux, data.priceUnavailable) -- inferred equivalent call
		local isActive
		if developerSubscription.productStatusType ~= nil then
			isActive = developerSubscription.productStatusType == ProductStatusType.Active
		end

		table.insert(mappedDeveloperProducts, {
			id = developerSubscription.id,
			identity = identity("Subscription", developerSubscription.id), -- inferred equivalent call
			productKind = "Subscription",
			canManage = false,
			name = developerSubscription.name or data.subscriptionType,
			price = price,
			priceInRobux = priceInRobux,
			showRobuxIcon = showRobuxIcon,
			isForSale = isActive,
			isImmutable = developerSubscription.productStatusType == ProductStatusType.ToBeActivated
				or developerSubscription.productStatusType == ProductStatusType.ToBeDeactivated,
			kind = data.subscriptionType,
			saleStatus = if isActive == nil then nil elseif isActive then data.onSale else data.offSale,
			image = if developerSubscription.imageAssetId ~= nil
				then `rbxassetid://{developerSubscription.imageAssetId}`
				else nil,
			description = developerSubscription.description or "",
		})
	end
end

local function mapMonetizationCatalog(data, data2)
	local mappedDeveloperProducts = mapDeveloperProductsToMonetizationProducts(data.developerProducts, {
		formatDefaultProductName = data2.formatDefaultProductName,
		priceUnavailable = data2.priceUnavailable,
		productType = data2.developerProductType,
		onSale = data2.onSale,
		offSale = data2.offSale,
	})
	for _, mappedDeveloperProduct in mappedDeveloperProducts do
		mappedDeveloperProduct.identity = identity("DeveloperProduct", mappedDeveloperProduct.id) -- inferred equivalent call
		mappedDeveloperProduct.productKind = "DeveloperProduct"
		mappedDeveloperProduct.canManage = true
		mappedDeveloperProduct.showRobuxIcon = mappedDeveloperProduct.priceInRobux ~= nil
	end
	mapGamePasses(data.gamePasses, data2, mappedDeveloperProducts)
	mapSubscriptions(data.subscriptions, data2, mappedDeveloperProducts)
	return mappedDeveloperProducts
end

return mapMonetizationCatalog