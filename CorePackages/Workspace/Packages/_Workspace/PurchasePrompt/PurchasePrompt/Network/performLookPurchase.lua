local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent

local PurchaseError = require(PurchasePrompt.Enums.PurchaseError)
local Http = require(parent.Http)
local Promise = require(PurchasePrompt.Promise)
local ItemType = require(PurchasePrompt.Enums.ItemType)
local IAPExperience = require(parent.IAPExperience)
local Logging = require(parent.AppCommonLib).Logging

local PerformFetch = Http.PerformFetch
local isEconomicRestrictionResponse = IAPExperience.Utility.isEconomicRestrictionResponse
local types = require(PurchasePrompt.types)
local PurchaseItemsTypes = require(parent.AvatarExperienceCommon.PurchaseItemsTypes)
local Constants = require(PurchasePrompt.Misc.Constants)

local FFlagPurchasePromptFetchCartPricingForLooks = require(PurchasePrompt.Parent.SharedFlags).FFlagPurchasePromptFetchCartPricingForLooks
local FFlagMomentsAvatarRecommendationActions = require(PurchasePrompt.Parent.SharedFlags).FFlagMomentsAvatarRecommendationActions

local _ = {
	Unspecified = "Unspecified",
	Success = "Success",
	Failure = "Failure",
	PartialSuccess = "PartialSuccess",
}

if FFlagPurchasePromptFetchCartPricingForLooks then
	local function toLegacyLookPurchaseResult(player, bulkPurchaseLineItemsByCollectibleProductId)
		local assetPurchaseStatus = {}
		local bundlePurchaseStatus = {}
		local count = 0
		local count2 = 0

		for _, fulfillmentGroup in ipairs(player.fulfillmentGroups or {}) do
			for _, lineItem in ipairs(fulfillmentGroup.lineItems or {}) do
				local bulkPurchaseLineItem = bulkPurchaseLineItemsByCollectibleProductId[lineItem.collectibleProductId]
				if bulkPurchaseLineItem == nil then
					continue
				end

				local text = lineItem.status == "SUCCEEDED" and "Success" or "Failure"

				count2 += 1
				if text == "Success" then
					count += 1
				end

				if bulkPurchaseLineItem.itemType == Constants.ProductType.Asset then
					assetPurchaseStatus[bulkPurchaseLineItem.itemId] = text
				else
					bundlePurchaseStatus[bulkPurchaseLineItem.itemId] = text
				end
			end
		end

		local purchaseLookStatus = count2 > 0 and count == count2 and "Success"
			or count > 0 and "PartialSuccess"
			or "Failure"

		return {
			purchaseLookStatus = purchaseLookStatus,
			assetPurchaseStatus = assetPurchaseStatus,
			bundlePurchaseStatus = bundlePurchaseStatus,
			robuxSpent = if FFlagMomentsAvatarRecommendationActions and player.receipt ~= nil
				then player.receipt.totalSpentRobux
				else nil,
		}
	end

	local function performLookPurchase(player, p: string, p2)
		local bulkPurchaseLineItemsByCollectibleProductId = {}
		local list = {}
		for _, bulkPurchaseLineItem in ipairs(p2.bulkPurchaseLineItems or {}) do
			bulkPurchaseLineItemsByCollectibleProductId[bulkPurchaseLineItem.collectibleProductId] = bulkPurchaseLineItem
			table.insert(list, {
				collectibleProductId = bulkPurchaseLineItem.collectibleProductId,
				collectibleItemId = bulkPurchaseLineItem.collectibleItemId,
				agreedPriceRobux = bulkPurchaseLineItem.agreedPriceRobux,
				rentalOption = if bulkPurchaseLineItem.rentalDays and bulkPurchaseLineItem.rentalDays > 0
					then { durationDays = bulkPurchaseLineItem.rentalDays }
					else nil,

				offerIds = bulkPurchaseLineItem.offerIds,
			})
		end

		if #list == 0 then
			return Promise.reject(PurchaseError.UnknownFailure)
		end

		return player.performLookPurchaseBulkPurchase(p, p2.idempotencyKey, list)
			:andThen(function(err)
				if type(err) ~= "table" then
					Logging.warn("Response from performLookPurchase is malformed!")
					return Promise.reject(PurchaseError.UnknownFailure)
				end

				if isEconomicRestrictionResponse(err) then
					return Promise.reject(err)
				end

				local legacyLookPurchaseResult = toLegacyLookPurchaseResult(
					err,
					bulkPurchaseLineItemsByCollectibleProductId
				)

				if
					legacyLookPurchaseResult.purchaseLookStatus == "Success"
					or legacyLookPurchaseResult.purchaseLookStatus == "PartialSuccess"
				then
					return Promise.resolve(legacyLookPurchaseResult)
				end

				return Promise.reject(PurchaseError.UnknownFailure)
			end, function(err)
				return Promise.reject(err)
			end)
	end

	return performLookPurchase
end
local function performLookPurchase(player, p: string, p2)
	return player.performLookPurchase(p, p2):andThen(function(err)
		if type(err) ~= "table" then
			Logging.warn("Response from performLookPurchase is malformed!")
			return Promise.reject(PurchaseError.UnknownFailure)
		end

		if isEconomicRestrictionResponse(err) then
			return Promise.reject(err)
		end

		if err.purchaseLookStatus == "Success" or err.purchaseLookStatus == "PartialSuccess" then
			return Promise.resolve(err)
		end

		return Promise.reject(PurchaseError.UnknownFailure)
	end, function(err)
		return Promise.reject(err)
	end)
end

return performLookPurchase