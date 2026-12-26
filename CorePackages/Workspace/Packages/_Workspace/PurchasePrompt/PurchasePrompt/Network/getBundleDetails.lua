local Package = script.Parent.Parent

local PurchaseError = require(Package.Enums.PurchaseError)
local Promise = require(Package.Promise)
local LuauPolyfill = require(Package.Parent.LuauPolyfill)

local FFlagRefreshPriceOnRetryAfterUpsell = require(Package.Flags.FFlagRefreshPriceOnRetryAfterUpsell)

local FFlagEnableFetchCartPricingDuringInExperience = require(Package.Parent.SharedFlags).FFlagEnableFetchCartPricingDuringInExperience
local getCatalogItemDetails = require(Package.Network.getCatalogItemDetails)
local getResellers = require(Package.Network.getResellers)
local resolveRefreshedExpectedPrice = require(Package.Utils.resolveRefreshedExpectedPrice)
local FFlagFixTimedOptionRefresh = require(Package.Flags.FFlagFixTimedOptionRefresh)
local resolveRefreshedProductInfo = require(Package.Utils.resolveRefreshedProductInfo)

local function convertDiscountInfoToPriceDiscountDetails(discountInformation)
	if not discountInformation or type(discountInformation.discounts) ~= "table" then
		return nil
	end
	local result = {}
	for _, discount in ipairs(discountInformation.discounts) do
		table.insert(result, {
			Type = discount.discountCampaign,
			AmountInRobux = discount.robuxDiscountAmount,
			Percent = discount.robuxDiscountPercentage,
		})
	end
	return result
end

local function normalizeBundleFields(state)
	if not state.UserBasePriceInRobux then
		local discountInformation = state.discountInformation
		state.UserBasePriceInRobux = state.BasePriceInRobux
			or (if discountInformation then discountInformation.originalPrice else nil)
			or state.PriceInRobux
			or (if state.product then state.product.priceInRobux else nil)
			or 0
	end

	if not state.PriceDiscountDetails and state.discountInformation then
		state.PriceDiscountDetails = convertDiscountInfoToPriceDiscountDetails(state.discountInformation)
	end

	return state
end

local function getBundleDetails(p, p2, data, callback)
	local bundleDetails = p.getBundleDetails(p2)
		:andThen(function(state)
			if
				FFlagEnableFetchCartPricingDuringInExperience
				and state.collectibleItemDetail
				and state.collectibleItemDetail.collectibleItemId
				and callback
			then
				return callback(state.collectibleItemDetail.collectibleItemId)
					:andThen(function()
						return normalizeBundleFields(state)
					end)
					:catch(function()
						return normalizeBundleFields(state)
					end)
			end

			return Promise.resolve(normalizeBundleFields(state))
		end)
		:catch(function(_)
			return Promise.reject(PurchaseError.UnknownFailure)
		end)

	if not FFlagRefreshPriceOnRetryAfterUpsell or not data then
		return bundleDetails
	end

	local collectibleItemId = data.collectibleItemId
	local collectibleItemInstanceId = data.collectibleItemInstanceId

	local refreshedExpectedPrice = Promise.all({
		catalogItemDetails = getCatalogItemDetails(p, p2, "bundle"):catch(function()
			return nil
		end),
		resellersData = if collectibleItemInstanceId and collectibleItemInstanceId ~= "" and collectibleItemId and collectibleItemId ~= ""
			then getResellers(p, collectibleItemId, 10):catch(function()
				return nil
			end)
			else Promise.resolve(nil),
	}):andThen(function(p)
		if FFlagFixTimedOptionRefresh then
			return resolveRefreshedProductInfo(
				p.catalogItemDetails,
				p.resellersData,
				collectibleItemInstanceId,
				data.timedOptionDays
			)
		end
		return (resolveRefreshedExpectedPrice(
			p.catalogItemDetails,
			p.resellersData,
			collectibleItemInstanceId,
			data.timedOptionDays
		))
	end)

	return Promise.all({
		bundleDetails = bundleDetails,
		refreshedExpectedPrice = refreshedExpectedPrice,
	}):andThen(function(p)
		local bundleDetails = p.bundleDetails
		if FFlagFixTimedOptionRefresh then
			local refreshedExpectedPrice = p.refreshedExpectedPrice
			if refreshedExpectedPrice ~= nil then
				for k, bundleDetail in pairs(refreshedExpectedPrice) do
					bundleDetails[k] = bundleDetail
				end
			end
		else
			bundleDetails.refreshedExpectedPrice = p.refreshedExpectedPrice
		end
		return bundleDetails
	end)
end

return getBundleDetails