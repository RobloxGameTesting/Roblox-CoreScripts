local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local AssetInfo = require(ProfilePlatform.Common.AssetInfo)
local CatalogNetworking = require(parent.CatalogNetworking)
local AvatarExperienceInspectAndBuy = require(parent.AvatarExperienceInspectAndBuy)
local getPriceStatusInShop = AvatarExperienceInspectAndBuy.Utils.getPriceStatusInShop
local PriceStatus = AvatarExperienceInspectAndBuy.Enums.PriceStatus
local Types = require(ProfilePlatform.Common.Types)
local Enums = require(ProfilePlatform.Common.Enums)
local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local SalesLocationType = AvatarExperienceCommon.Enums.SalesLocationType
local sendProfilePurchaseEvents = require(ProfilePlatform.Analytics.sendProfilePurchaseEvents)

local set = {
	[61] = true,
	[60] = true,
	[55] = true,
	[56] = true,
	[57] = true,
	[58] = true,
	[59] = true,
	[48] = true,
	[9] = true,
}

local set2 = {}
for _, enumItem in Enum.AvatarAssetType:GetEnumItems() do
	if not set[enumItem.Value] then
		set2[enumItem.Value] = true
	end
end

local function getPriceStatusForProfile(p) -- 4 equivalent calls inferred from this helper
	return getPriceStatusInShop(p)
end

local function isWearableAssetType(assetType: number): boolean -- 2 equivalent calls inferred from this helper
	return set2[assetType] == true
end

local function expandBundleToAssetIds(p)
	local result = {}
	if p.bundledItems then
		for _, bundledItem in p.bundledItems do
			if bundledItem.type == "Asset" then
				table.insert(result, bundledItem.id)
			end
		end
	end
	return result
end

local function collectBundleComponentIds(items, dict)
	local idSet = {}
	for _, item in items do
		local entry = dict[item]
		if entry and entry.assetsInBundle then
			for _, v in entry.assetsInBundle do
				idSet[tostring(v.id)] = true
			end
		end
	end
	return idSet
end

local function isPurchasableStatus(priceStatus: string): boolean -- 2 equivalent calls inferred from this helper
	return priceStatus == PriceStatus.Free
		or priceStatus == PriceStatus.PurchaseFromRoblox
		or priceStatus == PriceStatus.PurchaseFromResale
end

local function isItemPurchasable(item) -- 1 equivalent call inferred from this helper
	if item.isOwned then
		return false
	end
	return isPurchasableStatus(getPriceStatusForProfile(item)) and item.collectibleProductId ~= nil -- inferred equivalent call
end

local function getEffectivePrice(item) -- 1 equivalent call inferred from this helper
	if getPriceStatusForProfile(item) == PriceStatus.PurchaseFromResale then -- inferred equivalent call
		return item.collectibleItemDetails and item.collectibleItemDetails.lowestResalePrice or 0
	end
	return item.priceInRobux or 0
end

local function buildPurchaseRequest(items, flag: boolean)
	local purchaseRequest = {
		lineItems = {},
		totalPrice = 0,
		count = 0,
		purchasedWearIds = {},
		purchasedItemIds = {},
		purchasedBundleIds = {},
		purchasedItems = if flag then {} else nil,
	}
	local bundleAssetIdSet = {}
	for _, item in items do
		local id = item.id
		if not id or not isItemPurchasable(item) then -- inferred equivalent call
			continue
		end

		local effectivePrice = getEffectivePrice(item) -- inferred equivalent call

		local productId
		if getPriceStatusForProfile(item) == PriceStatus.PurchaseFromResale and item.collectibleItemDetails then -- inferred equivalent call
			productId = item.collectibleItemDetails.collectibleLowestAvailableResaleProductId
				or item.collectibleProductId
		else
			productId = item.collectibleProductId
		end
		table.insert(purchaseRequest.lineItems, {
			collectibleProductId = productId,
			agreedPriceRobux = effectivePrice,
		})
		purchaseRequest.totalPrice += effectivePrice
		purchaseRequest.count += 1
		table.insert(purchaseRequest.purchasedItemIds, id)
		if purchaseRequest.purchasedItems then
			table.insert(purchaseRequest.purchasedItems, {
				itemId = id,
				itemType = item.itemType,
				itemSubType = tonumber(item.itemSubType),
				priceInRobux = effectivePrice,
			})
		end
		if item.itemType == Enums.ItemTypes.Bundle then
			table.insert(purchaseRequest.purchasedBundleIds, id)
		end
		local number = tonumber(id)
		local bundleAssetIds
		if #item.bundleAssetIds > 0 then
			bundleAssetIds = item.bundleAssetIds
		elseif number then
			bundleAssetIds = { number }
		else
			bundleAssetIds = {}
		end
		for _, bundleAssetId in bundleAssetIds do
			if not bundleAssetIdSet[bundleAssetId] then
				bundleAssetIdSet[bundleAssetId] = true
				table.insert(purchaseRequest.purchasedWearIds, bundleAssetId)
			end
		end
	end
	return purchaseRequest
end

local function normalizeSaleLocationType(data) -- 1 equivalent call inferred from this helper
	if data.saleLocationType == SalesLocationType.ShopOnly then
		return SalesLocationType.ShopAndAllExperiences
	end
	return data.saleLocationType
end

local function resolveIsOwned(data, p, flag: boolean?): boolean? -- 1 equivalent call inferred from this helper
	if p and p.quantityOwned ~= nil then
		return p.quantityOwned > 0
	elseif flag ~= nil then
		return flag
	end
	return data.owned == true
end

local function buildItemRestrictions(data) -- 1 equivalent call inferred from this helper
	local itemRestrictions = data.itemRestrictions
	if not itemRestrictions or #itemRestrictions == 0 then
		return nil
	end
	local itemRestrictionSet = {}
	for _, itemRestriction in itemRestrictions do
		itemRestrictionSet[itemRestriction] = true
	end
	return itemRestrictionSet
end

local function buildCollectibleItemDetails(data, p, collectibleLowestAvailableResaleProductId: string?)
	local hasResellers = data.hasResellers
		or data.unitsAvailableForConsumption
		or data.totalQuantity
		or data.lowestResalePrice
		or p and p.quantityOwned
	local collectibleItemDetails
	if hasResellers then
		collectibleItemDetails = {
			hasResellers = data.hasResellers,
			unitsAvailableForConsumption = data.unitsAvailableForConsumption,
			totalQuantity = data.totalQuantity,
			lowestResalePrice = data.lowestResalePrice,
			resellableCount = if p then p.quantityOwned else nil,
			collectibleLowestAvailableResaleProductId = collectibleLowestAvailableResaleProductId,
		}
	end
	return collectibleItemDetails
end

local function buildAssetsInBundle(data, p)
	local assetsInBundle
	if p and p.assetsInBundle then
		local list = {}
		for _, v in p.assetsInBundle do
			table.insert(list, {
				id = tostring(v.id),
				assetType = tostring(v.assetType),
				isIncluded = v.isIncluded,
			})
		end
		assetsInBundle = list
	elseif data.bundledItems then
		local list = {}
		for _, bundledItem in data.bundledItems do
			if bundledItem.type == "Asset" and bundledItem.assetType then
				table.insert(list, {
					id = tostring(bundledItem.id),
					assetType = tostring(bundledItem.assetType),
				})
			end
		end
		if #list > 0 then
			assetsInBundle = list
		end
	end
	return assetsInBundle
end

local function computeBundleParts(data, p, dict)
	local count = 0
	local result = {}
	if p and p.assetsInBundle then
		for _, v in p.assetsInBundle do
			if dict[tostring(v.id)] then
				count += 1
				if isWearableAssetType(v.assetType) then -- inferred equivalent call
					table.insert(result, v.id)
				end
			end
		end
	elseif data.bundledItems then
		for _, bundledItem in data.bundledItems do
			if bundledItem.type == "Asset" then
				count += 1
				if bundledItem.assetType and isWearableAssetType(bundledItem.assetType) then -- inferred equivalent call
					table.insert(result, bundledItem.id)
				end
			end
		end
	end
	return count, result
end

local function extractTaxonomyName(data) -- 1 equivalent call inferred from this helper
	if data.taxonomy and #data.taxonomy > 0 then
		return data.taxonomy[1].taxonomyName
	end
	return nil
end

local function buildItemData(
	data,
	p,
	p2,
	p3: string?,
	flag: boolean?,
	collectibleLowestAvailableResaleProductId: string?
)
	local assetType = data.assetType or data.bundleType
	local bundlePartsCount, bundleAssetIds = computeBundleParts(data, p, p2)
	local itemType = data.itemType or "Asset"

	return {
		id = tostring(data.id),
		name = data.name,
		itemType = itemType,
		itemSubType = if assetType then tostring(assetType) else nil,
		priceInRobux = data.price,
		creator = {
			creatorId = tostring(data.creatorTargetId or ""),
			creatorName = data.creatorName,
			creatorHasVerifiedBadge = data.creatorHasVerifiedBadge,
		},
		saleLocationType = normalizeSaleLocationType(data), -- inferred equivalent call
		isOffSale = data.isOffSale,
		isOwned = resolveIsOwned(data, p, flag), -- inferred equivalent call
		noPriceStatus = if p then p.noPriceStatus else nil,
		catalogPriceStatus = data.priceStatus,
		collectibleItemId = data.collectibleItemId,
		itemRestrictions = buildItemRestrictions(data), -- inferred equivalent call
		collectibleItemDetails = buildCollectibleItemDetails(data, p, collectibleLowestAvailableResaleProductId),
		assetsInBundle = buildAssetsInBundle(data, p),
		collectibleProductId = if p then p.collectibleProductId else p3,
		bundlePartsCount = bundlePartsCount,
		bundleAssetIds = bundleAssetIds,
		taxonomyName = extractTaxonomyName(data), -- inferred equivalent call
	}
end

local function sortDisplayItems(list)
	table.sort(list, function(a, b): boolean
		local function sortKey(p): number -- 2 equivalent calls inferred from this helper
			local priceStatus = getPriceStatusForProfile(p) -- inferred equivalent call
			if isPurchasableStatus(priceStatus) then -- inferred equivalent call
				return 0
			elseif priceStatus == PriceStatus.Owned or priceStatus == PriceStatus.QuantityLimitReached then
				return 1
			end
			return 2
		end

		return sortKey(a) < sortKey(b) -- inferred equivalent call
	end)

	return list
end

return {
	isWearableAssetType = isWearableAssetType,
	expandBundleToAssetIds = expandBundleToAssetIds,
	collectBundleComponentIds = collectBundleComponentIds,
	buildItemData = buildItemData,
	isPurchasableStatus = isPurchasableStatus,
	isItemPurchasable = isItemPurchasable,
	getEffectivePrice = getEffectivePrice,
	buildPurchaseRequest = buildPurchaseRequest,
	sortDisplayItems = sortDisplayItems,
	getPriceStatus = getPriceStatusForProfile,
	PriceStatusEnum = PriceStatus,
}