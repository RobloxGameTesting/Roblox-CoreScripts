local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local setCurrentToastMessage = require(parent.ToastRodux).Actions.SetCurrentToastMessage

local CatalogNetworking = require(parent.CatalogNetworking)
local PurchaseDetailsStore = CatalogNetworking.PurchaseDetailsStore
local BundleOwnershipStore = CatalogNetworking.BundleOwnershipStore

local ProfileWrapperContext = require(ProfilePlatform.Contexts.ProfileWrapperContext)

local AvatarExperienceAnalytics = require(parent.AvatarExperienceAnalytics)
local MarketplaceUnifiedAction = AvatarExperienceAnalytics.UnifiedEventLogEnums.MarketplaceUnifiedAction

local Enums = require(ProfilePlatform.Common.Enums)
local sendProfilePurchaseEvents = require(ProfilePlatform.Analytics.sendProfilePurchaseEvents)

local FFlagProfileInspectAndBuyRefreshBalanceAfterPurchase = require(ProfilePlatform.Flags.FFlagProfileInspectAndBuyRefreshBalanceAfterPurchase)
local FFlagProfileUnifiedPurchaseLogging = require(ProfilePlatform.Flags.FFlagProfileUnifiedPurchaseLogging)

local function buildEquippableAssets(purchasedWearIds, ownedAssetIds, wearTypeMap)
	local equippableAssets = {}
	local assetIdSet = {}

	local function append(assetIds)
		for _, assetId in assetIds do
			if assetIdSet[assetId] then
				continue
			end
			local assetTypeId = wearTypeMap[assetId]
			if not assetTypeId then
				continue
			end
			assetIdSet[assetId] = true
			table.insert(equippableAssets, {
				assetTypeId = tostring(assetTypeId),
				assetId = tostring(assetId),
			})
		end
	end

	append(purchasedWearIds)
	append(ownedAssetIds)

	return equippableAssets
end

local function parseLineItems(lineItems)
	local result = {}
	local bundleIds = {}
	local count = 0

	for _, lineItem in lineItems do
		if lineItem.status == "SUCCEEDED" then
			if lineItem.bundleId then
				table.insert(bundleIds, tostring(lineItem.bundleId))
				table.insert(result, tostring(lineItem.bundleId))
			elseif lineItem.assetId then
				table.insert(result, tostring(lineItem.assetId))
			end
		else
			count += 1
		end
	end

	return result, bundleIds, count
end

local function buildPurchasedItems(lineItems, purchasedItems)
	local itemSubTypesByItemId = {}
	if purchasedItems then
		for _, purchasedItem in purchasedItems do
			if purchasedItem.itemSubType then
				itemSubTypesByItemId[purchasedItem.itemId] = purchasedItem.itemSubType
			end
		end
	end

	local purchasedItems2 = {}

	for _, lineItem in lineItems do
		if lineItem.status ~= "SUCCEEDED" then
			continue
		end

		local id
		if lineItem.bundleId then
			id = tostring(lineItem.bundleId)
		elseif lineItem.assetId then
			id = tostring(lineItem.assetId)
		end

		if id then
			table.insert(purchasedItems2, {
				itemId = id,
				itemType = if lineItem.bundleId then Enums.ItemTypes.Bundle else Enums.ItemTypes.Asset,
				itemSubType = itemSubTypesByItemId[id],
				priceInRobux = lineItem.agreedPriceRobux,
			})
		end
	end

	return purchasedItems2
end

local function HandlePurchaseItemsSuccess(data)
	local responseBody = data.result and data.result.responseBody
	local fulfillmentGroups = responseBody and responseBody.fulfillmentGroups

	local lineItems = fulfillmentGroups and fulfillmentGroups[1] and fulfillmentGroups[1].lineItems or {}

	local lineItems2, bundleIds, count = parseLineItems(lineItems)

	if FFlagProfileUnifiedPurchaseLogging then
		sendProfilePurchaseEvents(
			MarketplaceUnifiedAction.PURCHASE_SUCCESS,
			buildPurchasedItems(lineItems, data.purchasedItems),
			data.profileWrapperContext.profileType
		)
	end

	PurchaseDetailsStore.markItemsOwned(lineItems2)
	if #bundleIds > 0 then
		BundleOwnershipStore.markOwned(bundleIds)
	end

	if data.isWearAfterPurchaseChecked and data.profileWrapperContext.postPurchase then
		local equippableAssets = buildEquippableAssets(
			data.purchasedWearIds or {},
			data.ownedAssetIds or {},
			data.wearTypeMap or {}
		)
		if #equippableAssets > 0 then
			if data.avatarSaveContext and data.avatarSaveContext.autoSaveNextNewSaveData then
				data.avatarSaveContext.autoSaveNextNewSaveData()
			end
			data.profileWrapperContext.postPurchase.wearAfterPurchase(equippableAssets)
		end
	end

	if FFlagProfileInspectAndBuyRefreshBalanceAfterPurchase and #lineItems2 > 0 then
		local postPurchase = data.profileWrapperContext.postPurchase
		if postPurchase and postPurchase.refreshRobuxBalance then
			postPurchase.refreshRobuxBalance()
		end
	end
	local currentToastMessage

	if count == 0 then
		currentToastMessage = {
			toastMessage = if #lineItems2 == 1
				then data.localized.purchaseSuccessSingular
				else data.localized.purchaseSuccessPlural,
			isLocalized = true,
			toastType = "PurchaseMessage",
		}
	else
		currentToastMessage = {
			toastMessage = data.localized.purchasePartialFailure,
			isLocalized = true,
			toastType = "PurchaseMessage",
		}
	end
	data.dispatch(setCurrentToastMessage(currentToastMessage))
end

return HandlePurchaseItemsSuccess