local IAPExperience = script:FindFirstAncestor("IAPExperience")
local decodeLuauUnicodeEscapes = require(IAPExperience.Utility.decodeLuauUnicodeEscapes)
local PricingTypes = require(script.Parent.Parent.PricingTypes)

local DiscountType = PricingTypes.DiscountType

local SharedFlags = require(IAPExperience.Parent.SharedFlags)
local FFlagPurchasePromptFetchCartPricingForLooks = SharedFlags.FFlagPurchasePromptFetchCartPricingForLooks

local config = {
	RobloxPlus = "ROBLOX_PLUS",
	MarketplaceOffer = "MARKETPLACE_OFFER",
	Offer = "OFFER",
}

local function getCartLineSalePriceInRobux(p)
	if type(p) ~= "table" then
		return nil
	end
	local priceInRobux = p.priceInRobux
	if type(priceInRobux) ~= "number" or priceInRobux < 0 then
		return nil
	end
	return priceInRobux
end

local function getCartLineRegularPriceInRobux(p, p2: number)
	if type(p) == "table" then
		local regularPriceInRobux = p.regularPriceInRobux
		if type(regularPriceInRobux) == "number" and regularPriceInRobux >= p2 then
			return regularPriceInRobux
		end
	end
	return p2
end

local function extractCartPricingMarketingOffers(p)
	local cartPricingMarketingOffers = {}
	if type(p) ~= "table" then
		return cartPricingMarketingOffers
	end
	local availableOffers = p.availableOffers
	if type(availableOffers) ~= "table" then
		return cartPricingMarketingOffers
	end
	for _, availableOffer in availableOffers do
		if type(availableOffer) == "table" then
			local offerId = availableOffer.offerId
			local localizedDescription = availableOffer.localizedDescription
			if
				type(offerId) == "string"
				and offerId ~= ""
				and type(localizedDescription) == "string"
				and localizedDescription ~= ""
			then
				local expirationTimeUtc = availableOffer.expirationTimeUtc
				table.insert(cartPricingMarketingOffers, {
					offerId = offerId,
					localizedDescription = decodeLuauUnicodeEscapes(localizedDescription),
					selected = availableOffer.selected == true,
					expirationTimeUtc = if type(expirationTimeUtc) == "string" and expirationTimeUtc ~= ""
						then expirationTimeUtc
						else nil,
				})
			end
		end
	end

	return cartPricingMarketingOffers
end

local function mapCartPricingDiscountType(kind: string) -- 2 equivalent calls inferred from this helper
	if kind == "ROBLOX_PLUS" then
		return DiscountType.RobloxPlusSubscription
	end
	return DiscountType.Uncategorized
end

local function extractDiscountRowsFromLineItems(items)
	local discountRowsFromLineItems = {}
	if type(items) ~= "table" then
		return discountRowsFromLineItems
	end
	for _, item in items do
		if type(item) ~= "table" then
			continue
		end
		local discountInformation = item.discountInformation
		if type(discountInformation) ~= "table" then
			continue
		end
		local discounts = discountInformation.discounts
		if type(discounts) == "table" then
			for _, discount in discounts do
				if type(discount) ~= "table" then
					continue
				end
				local robuxDiscountAmount = discount.robuxDiscountAmount
				local localizedDiscountAttribution = discount.localizedDiscountAttribution

				if
					type(robuxDiscountAmount) ~= "number"
					or robuxDiscountAmount <= 0
					or type(localizedDiscountAttribution) ~= "string"
					or localizedDiscountAttribution == ""
				then
					continue
				end

				table.insert(discountRowsFromLineItems, {
					type = if discount.discountType == config.RobloxPlus
						then mapCartPricingDiscountType("ROBLOX_PLUS") -- inferred equivalent call
						else mapCartPricingDiscountType(nil), -- inferred equivalent call
					amountInRobux = robuxDiscountAmount,
					percent = 0,
					localizedDiscountAttribution = decodeLuauUnicodeEscapes(localizedDiscountAttribution),
				})
			end
		end
	end
	return discountRowsFromLineItems
end

local function isOfferDiscountType(kind: string): boolean -- 1 equivalent call inferred from this helper
	return kind == "MARKETPLACE_OFFER" or kind == "OFFER"
end

local function consolidateRobloxPlusDiscounts(items)
	local result = {}
	local len
	for _, item in items do
		if item.type ~= DiscountType.RobloxPlusSubscription then
			table.insert(result, item)
		elseif len == nil then
			table.insert(result, {
				type = item.type,
				amountInRobux = item.amountInRobux,
				percent = item.percent,
				localizedDiscountAttribution = item.localizedDiscountAttribution,
			})
			len = #result
		else
			result[len].amountInRobux += item.amountInRobux
		end
	end
	return result
end

local function computePriceWithoutOffersDiscounts(items, p: number)
	local priceWithoutOffersDiscounts = p
	if type(items) ~= "table" then
		return priceWithoutOffersDiscounts
	end
	for _, item in items do
		if type(item) ~= "table" then
			continue
		end
		local discountInformation = item.discountInformation
		if type(discountInformation) ~= "table" then
			continue
		end
		local discounts = discountInformation.discounts
		if type(discounts) == "table" then
			for _, discount in discounts do
				if type(discount) == "table" then
					local discountType = discount.discountType
					local offerDiscountType = isOfferDiscountType("MARKETPLACE_OFFER") -- inferred equivalent call
					if discountType ~= config.MarketplaceOffer then
						offerDiscountType = discountType == config.Offer
					end

					if offerDiscountType then
						local robuxDiscountAmount = discount.robuxDiscountAmount
						if type(robuxDiscountAmount) == "number" and robuxDiscountAmount > 0 then
							priceWithoutOffersDiscounts += robuxDiscountAmount
						end
					end
				end
			end
		end
	end

	return priceWithoutOffersDiscounts
end

local function extractCartPricingSavingsSummary(p)
	if type(p) ~= "table" then
		return nil
	end
	local savingsSummary = p.savingsSummary
	if type(savingsSummary) ~= "string" or savingsSummary == "" then
		return nil
	end
	return decodeLuauUnicodeEscapes(savingsSummary)
end

return {
	getCartLineSalePriceInRobux = getCartLineSalePriceInRobux,
	getCartLineRegularPriceInRobux = getCartLineRegularPriceInRobux,
	extractCartPricingMarketingOffers = extractCartPricingMarketingOffers,
	extractDiscountRowsFromLineItems = extractDiscountRowsFromLineItems,
	consolidateRobloxPlusDiscounts =
		if FFlagPurchasePromptFetchCartPricingForLooks then consolidateRobloxPlusDiscounts else nil,

	computePriceWithoutOffersDiscounts = computePriceWithoutOffersDiscounts,
	extractCartPricingSavingsSummary = extractCartPricingSavingsSummary,
}