local AvatarExperienceInspectAndBuy = script:FindFirstAncestor("AvatarExperienceInspectAndBuy")
local parent = AvatarExperienceInspectAndBuy.Parent
local Types = require(AvatarExperienceInspectAndBuy.Types)
local AvatarExperienceModel = require(AvatarExperienceInspectAndBuy.Parent.AvatarExperienceModel)
local tutils = require(parent.tutils)
local ItemTypeEnum = AvatarExperienceModel.Enums.ItemTypeEnum

local FFlagAXMarketplaceLicensingItemCards = require(parent.AvatarExperienceFlags).FFlagAXMarketplaceLicensingItemCards
local FFlagAXIaBPlusExclusiveUpsell = require(parent.AvatarExperienceFlags).FFlagAXIaBPlusExclusiveUpsell

local function convertAssetInfoToItemData(data, p)
	local fieldCount = 0
	if p then
		fieldCount = tutils.fieldCount(p)
	end

	return {
		id = data.assetId,
		name = data.name,
		meta = data.meta,
		description = data.description,
		itemType = ItemTypeEnum.Asset,
		itemSubType = data.assetTypeId,
		creator = {
			creatorId = data.creatorId or "",
			creatorName = data.creatorName or "",
			creatorHasVerifiedBadge = data.creatorHasVerifiedBadge or false,
		},
		itemLicensingInfo = if FFlagAXMarketplaceLicensingItemCards then data.itemLicensingInfo else nil,
		saleLocationType = data.saleLocationType,
		itemRestrictions = data.itemRestrictions or {},
		priceInRobux = data.price,
		noPriceStatus = data.noPriceStatus,
		catalogPriceStatus = data.catalogPriceStatus,
		isOwned = data.owned,
		isOffSale = data.isOffSale,
		collectibleItemId = data.collectibleItemId,
		creatingUniverseId = data.creatingUniverseId,
		collectibleItemDetails = {
			quantityLimitPerUser = data.collectibleQuantityLimitPerUser,
			resellableCount = data.resellableCount or fieldCount,
			collectibleLowestAvailableResaleProductId = data.collectibleLowestAvailableResaleProductId,
			collectibleLowestAvailableResaleItemInstanceId = data.collectibleLowestAvailableResaleItemInstanceId,
			unitsAvailableForConsumption = data.remaining,

			hasResellers = data.hasResellers
				or data.collectibleLowestAvailableResaleProductId ~= nil
					and data.collectibleLowestAvailableResaleProductId ~= "",

			lowestResalePrice = data.collectibleLowestResalePrice or 0,
			totalQuantity = data.collectibleTotalQuantity or 0,
			experiences = data and data.saleLocation and data.saleLocation.UniverseIds or {},
		},
		favoritesDetails = {
			numFavorites = data.numFavorites,
			isFavorited = data.isFavorited,
		},
		timedOptions = data.timedOptions,
		isPlusExclusive = if FFlagAXIaBPlusExclusiveUpsell then data.isPlusExclusive else nil,
	}
end

return convertAssetInfoToItemData