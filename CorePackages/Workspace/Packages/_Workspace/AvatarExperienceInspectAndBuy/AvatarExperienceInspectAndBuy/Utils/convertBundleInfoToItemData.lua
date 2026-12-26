local AvatarExperienceInspectAndBuy = script:FindFirstAncestor("AvatarExperienceInspectAndBuy")
local parent = AvatarExperienceInspectAndBuy.Parent
local Types = require(AvatarExperienceInspectAndBuy.Types)
local AXCommon = require(AvatarExperienceInspectAndBuy.Parent.AXCommon)
local AvatarExperienceModel = require(AvatarExperienceInspectAndBuy.Parent.AvatarExperienceModel)
local ItemTypeEnum = AvatarExperienceModel.Enums.ItemTypeEnum
local SalesLocationType = AXCommon.Enums.SalesLocationType
local tutils = require(parent.tutils)

local FFlagAXMarketplaceLicensingItemCards = require(parent.AvatarExperienceFlags).FFlagAXMarketplaceLicensingItemCards

local function convertBundleInfoToItemData(data, p)
	local fieldCount = 0
	if p then
		fieldCount = tutils.fieldCount(p)
	end

	local assetsInBundle = {}

	if data.assetsInBundle then
		for _, v in data.assetsInBundle do
			table.insert(assetsInBundle, {
				id = tostring(v.id),
				assetType = tostring(v.assetType),
				isIncluded = v.isIncluded,
				meta = v.meta,
				name = v.name,
			})
		end
	end

	return {
		id = data.bundleId,
		name = data.name,
		description = data.description,
		itemType = ItemTypeEnum.Bundle,
		itemSubType = data.bundleType,
		creator = {
			creatorId = data.creatorId or "",
			creatorName = data.creatorName or "",
			creatorHasVerifiedBadge = data.creatorHasVerifiedBadge or false,
		},
		itemLicensingInfo = if FFlagAXMarketplaceLicensingItemCards then data.itemLicensingInfo else nil,
		saleLocationType = data.saleLocationType or SalesLocationType.Invalid,
		itemRestrictions = data.itemRestrictions or {},
		priceInRobux = data.price,
		noPriceStatus = data.noPriceStatus,
		catalogPriceStatus = data.catalogPriceStatus,
		isOwned = data.owned,
		hasResellers = data.hasResellers,
		isOffSale = data.isOffSale,
		collectibleItemId = data.collectibleItemId,
		collectibleItemDetails = {
			quantityLimitPerUser = data.collectibleQuantityLimitPerUser,
			collectibleLowestAvailableResaleProductId = data.collectibleLowestAvailableResaleProductId,
			collectibleLowestAvailableResaleItemInstanceId = data.collectibleLowestAvailableResaleItemInstanceId,
			unitsAvailableForConsumption = data.remaining,
			hasResellers = data.hasResellers,
			lowestResalePrice = data.collectibleLowestResalePrice,
			resellableCount = data.resellableCount or fieldCount,
			totalQuantity = data.collectibleTotalQuantity or 0,
		},
		assetsInBundle = assetsInBundle,
		favoritesDetails = {
			isFavorited = data.isFavorited,
			numFavorites = data.numFavorites,
		},
	}
end

return convertBundleInfoToItemData