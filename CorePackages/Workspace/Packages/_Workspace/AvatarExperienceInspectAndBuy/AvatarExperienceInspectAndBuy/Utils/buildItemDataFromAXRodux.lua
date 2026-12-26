local AvatarExperienceInspectAndBuy = script:FindFirstAncestor("AvatarExperienceInspectAndBuy")
local parent = AvatarExperienceInspectAndBuy.Parent
local Types = require(AvatarExperienceInspectAndBuy.Types)
local AXCommon = require(parent.AXCommon)
local AvatarExperienceRodux = require(parent.AvatarExperienceRodux)
local AvatarExperienceModel = require(parent.AvatarExperienceModel)
local tutils = require(parent.tutils)
local ItemTypeEnum = AvatarExperienceModel.Enums.ItemTypeEnum

local function buildCollectibleItemDetails(p, info)
	local collectibles = p.Collectibles
	local collectibleItemId = info.collectibleItemId

	local collectiblesItemInfo
	if collectibles and collectibleItemId and collectibles.CollectiblesItemInfo then
		collectiblesItemInfo = collectibles.CollectiblesItemInfo[collectibleItemId]
	end

	local collectiblesResellableInstance
	if collectibles and collectibleItemId and collectibles.CollectiblesResellableInstances then
		collectiblesResellableInstance = collectibles.CollectiblesResellableInstances[collectibleItemId]
	end

	local resellableCount
	if collectiblesResellableInstance then
		resellableCount = tutils.fieldCount(collectiblesResellableInstance)
	else
		resellableCount = 0
	end
	local lowestAvailableResaleProductId
	if collectiblesItemInfo then
		lowestAvailableResaleProductId = collectiblesItemInfo.lowestAvailableResaleProductId
	end

	return {
		quantityLimitPerUser = if collectiblesItemInfo then collectiblesItemInfo.quantityLimitPerUser else nil,
		resellableCount = resellableCount,
		collectibleProductId = if collectiblesItemInfo then collectiblesItemInfo.collectibleProductId else nil,
		collectibleLowestAvailableResaleProductId = lowestAvailableResaleProductId,
		collectibleLowestAvailableResaleItemInstanceId =
			if collectiblesItemInfo then collectiblesItemInfo.lowestAvailableResaleItemInstanceId else nil,

		unitsAvailableForConsumption = (if collectiblesItemInfo then collectiblesItemInfo.unitsAvailableForConsumption else nil)
			or info.numberRobloxHasAvailable,

		hasResellers = info.hasResellers
			or (if collectiblesItemInfo then collectiblesItemInfo.hasResellers else nil)
			or lowestAvailableResaleProductId ~= nil and lowestAvailableResaleProductId ~= "",

		lowestResalePrice = info.lowestResalePrice,
		totalQuantity = info.totalQuantity,
		experiences = info.experiences or (if collectiblesItemInfo then collectiblesItemInfo.experiences else nil),
	}
end

local function buildAssetsInBundle(items)
	if not items then
		return nil
	end

	local result = {}
	for _, item in items do
		table.insert(result, {
			id = tostring(item.id),
			assetType = if item.assetType ~= nil then tostring(item.assetType) else nil,
		})
	end
	return result
end

local function buildItemDataFromAXRodux(p, id: string, itemType)
	if not p then
		return nil
	end

	local info
	if itemType == ItemTypeEnum.Asset then
		info = if p.AssetInfos then p.AssetInfos[id] else nil
	elseif itemType == ItemTypeEnum.Bundle then
		info = if p.BundleInfos then p.BundleInfos[id] else nil
	end

	if not info then
		return nil
	end

	local creator = info.creator

	return {
		id = id,
		name = info.name,
		description = info.description,
		itemType = itemType,
		itemSubType = if itemType == ItemTypeEnum.Bundle then info.bundleType else info.assetType,
		creator = {
			creatorId = (if creator then creator.id else nil) or "",
			creatorName = (if creator then creator.name else nil) or info.creatorName or "",
			creatorHasVerifiedBadge = (if creator then creator.hasVerifiedBadge else nil) or false,
		},
		creatingUniverseId = info.creatingUniverseId,
		saleLocationType = info.saleLocationType,
		itemRestrictions = info.itemRestrictions or {},
		priceInRobux = info.priceInRobux,
		discountInformation = info.discountInformation,
		catalogPriceStatus = info.priceStatus,
		isOwned = info.isOwned,
		isOffSale = info.isOffSale,
		collectibleItemId = info.collectibleItemId,
		collectibleItemDetails = buildCollectibleItemDetails(p, info),
		assetsInBundle = if itemType == ItemTypeEnum.Bundle then buildAssetsInBundle(info.items) else nil,
		favoritesDetails = { numFavorites = info.favoriteCount },
		timedOptions = info.timedOptions,
		expirationTime = info.expirationTime,
	}
end

return buildItemDataFromAXRodux