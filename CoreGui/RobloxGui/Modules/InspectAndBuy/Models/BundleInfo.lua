local CorePackages = game:GetService("CorePackages")
local Cryo = require(CorePackages.Packages.Cryo)
local Dash = require(CorePackages.Packages.Dash)

local FFlagAXMarketplaceLicensing = require(CorePackages.Workspace.Packages.AvatarExperienceFlags).FFlagAXMarketplaceLicensing

local parent = script.Parent.Parent

local Constants = require(parent.Constants)
local AvatarExperienceInspectAndBuy = require(CorePackages.Workspace.Packages.AvatarExperienceInspectAndBuy)
local AvatarExperienceCommon = require(CorePackages.Workspace.Packages.AvatarExperienceCommon)
local ItemRestrictions = AvatarExperienceCommon.Enums.ItemRestrictions
local getRawItemLicensingInfo = AvatarExperienceCommon.Utils.getRawItemLicensingInfo
local parseItemLicensing = AvatarExperienceCommon.Utils.parseItemLicensing

local MockId = require(script.Parent.Parent.MockId)
local BundleInfo = {}

function BundleInfo.new()
	return {}
end

function BundleInfo.mock()
	local bundleInfo = BundleInfo.new()

	bundleInfo.name = ""
	bundleInfo.bundleId = MockId()
	bundleInfo.description = ""
	bundleInfo.bundleType = ""
	bundleInfo.creatorId = ""
	bundleInfo.creatorName = ""
	bundleInfo.productId = ""
	bundleInfo.isForSale = false
	bundleInfo.price = ""
	bundleInfo.assetIds = {}
	bundleInfo.numFavorites = 0
	bundleInfo.costumeId = ""
	bundleInfo.owned = false
	bundleInfo.isForSale = false
	bundleInfo.collectibleItemId = ""
	bundleInfo.collectibleIsLimited = nil
	bundleInfo.collectibleProductId = ""
	bundleInfo.collectibleLowestResalePrice = 0
	bundleInfo.collectibleLowestAvailableResaleProductId = ""
	bundleInfo.collectibleLowestAvailableResaleItemInstanceId = ""
	bundleInfo.collectibleQuantityLimitPerUser = 0
	bundleInfo.remaining = 0
	bundleInfo.productType = ""

	return bundleInfo
end

function BundleInfo.fromBulkPurchaseResult(player, p)
	local bundleInfo = BundleInfo.new()
	local itemRestrictions = if p and p.itemRestrictions then p.itemRestrictions else {}
	bundleInfo.resellableCount = if p and p.resellableCount then p.resellableCount else 0

	if
		player.status == Enum.MarketplaceItemPurchaseStatus.Success
		and player.type == Enum.MarketplaceProductType.AvatarBundle
	then
		bundleInfo.owned = true

		if
			itemRestrictions[ItemRestrictions.Collectible]
			or itemRestrictions[ItemRestrictions.Limited]
			or itemRestrictions[ItemRestrictions.LimitedUnique]
		then
			bundleInfo.resellableCount += 1
		end
	end
	return bundleInfo
end

function BundleInfo.fromGetFavoriteForAsset(bundleId: string, isFavorited: boolean)
	local bundleInfo = BundleInfo.new()
	bundleInfo.bundleId = tostring(bundleId)
	bundleInfo.isFavorited = isFavorited
	return bundleInfo
end

function BundleInfo.fromAvatarPreviewItem(data)
	local bundleInfo = BundleInfo.new()

	bundleInfo.name = data.name
	bundleInfo.description = data.description
	bundleInfo.price = data.priceInRobux
	bundleInfo.isForSale = data.isPurchasable
	bundleInfo.productId = tostring(data.productId)
	bundleInfo.collectibleItemId = data.collectibleItemId
	bundleInfo.collectibleProductId = data.collectibleProductId
	bundleInfo.owned = data.quantityOwned > 0
	bundleInfo.resellableCount = data.quantityOwned
	bundleInfo.creatorId = tostring(data.creator.id)
	bundleInfo.creatorName = data.creator.name
	bundleInfo.creatorHasVerifiedBadge = data.creator.hasVerifiedBadge
	bundleInfo.bundleId = tostring(data.id)
	bundleInfo.bundleType = tostring(data.bundleType)
	bundleInfo.noPriceStatus = data.noPriceStatus
	if FFlagAXMarketplaceLicensing then
		bundleInfo.itemLicensingInfo = parseItemLicensing(getRawItemLicensingInfo(data))
	end

	local assetsInBundle = {}
	if data.assetsInBundle then
		for _, v in data.assetsInBundle do
			table.insert(assetsInBundle, {
				id = tostring(v.id),
				assetType = tostring(v.assetType),
				isIncluded = v.isIncluded,
				meta = v.meta,
			})
		end
	end
	bundleInfo.assetsInBundle = assetsInBundle

	if data.itemRestrictions then
		local itemRestrictions = {}
		for _, itemRestriction in data.itemRestrictions do
			itemRestrictions[itemRestriction] = true
		end
		bundleInfo.itemRestrictions = itemRestrictions
	end

	return bundleInfo
end

function BundleInfo.fromGetAssetBundles(data)
	local bundleInfo = BundleInfo.new()

	bundleInfo.name = data.name
	bundleInfo.bundleId = tostring(data.id)
	bundleInfo.description = data.description
	bundleInfo.bundleType = data.bundleType
	bundleInfo.creatorId = tostring(data.creator.id)
	bundleInfo.creatorName = data.creator.name
	bundleInfo.productId = tostring(data.product.id)

	if data.collectibleItemDetail then
		bundleInfo.isForSale = data.collectibleItemDetail.saleStatus == Constants.SaleStatus.OnSale
		bundleInfo.collectibleItemId = data.collectibleItemDetail.collectibleItemId or ""
		bundleInfo.collectibleProductId = data.collectibleItemDetail.collectibleProductId or ""
		bundleInfo.collectibleLowestResalePrice = data.collectibleItemDetail.lowestResalePrice or 0
		bundleInfo.collectibleLowestAvailableResaleProductId = data.collectibleItemDetail.lowestAvailableResaleProductId
			or ""

		bundleInfo.collectibleLowestAvailableResaleItemInstanceId = data.collectibleItemDetail.lowestAvailableResaleItemInstanceId
			or ""

		bundleInfo.collectibleQuantityLimitPerUser = data.collectibleItemDetail.quantityLimitPerUser or 0

		bundleInfo.productType = Constants.ProductType.CollectibleItem

		bundleInfo.price = data.collectibleItemDetail.price

		bundleInfo.remaining = data.collectibleItemDetail.unitsAvailable or 0

		bundleInfo.collectibleIsLimited = data.collectibleItemDetail.collectibleItemType == "Limited"

		bundleInfo.saleLocation = data.collectibleItemDetail.saleLocation
	end

	bundleInfo.assetIds = {}

	for _, item in pairs(data.items) do
		if item.type == "UserOutfit" then
			bundleInfo.costumeId = tostring(item.id)
		else
			table.insert(bundleInfo.assetIds, tostring(item.id))
		end
	end

	return bundleInfo
end

function BundleInfo.fromGetItemDetailsV2(data)
	local bundleInfo = BundleInfo.new()

	bundleInfo.bundleId = tostring(data.id)
	bundleInfo.isForSale = data.isPurchasable
	bundleInfo.price = data.price or 0
	bundleInfo.hasResellers = data.hasResellers
	bundleInfo.collectibleItemId = data.collectibleItemId

	bundleInfo.remaining = data.unitsAvailableForConsumption
	bundleInfo.collectibleTotalQuantity = data.totalQuantity
	bundleInfo.collectibleLowestResalePrice = data.lowestResalePrice
	bundleInfo.isOffSale = data.isOffSale
	bundleInfo.saleLocationType = data.saleLocationType
	bundleInfo.numFavorites = data.favoriteCount
	bundleInfo.catalogPriceStatus = data.priceStatus
	local rawItemLicensingInfo = getRawItemLicensingInfo(data)
	if FFlagAXMarketplaceLicensing and rawItemLicensingInfo ~= nil then
		bundleInfo.itemLicensingInfo = parseItemLicensing(rawItemLicensingInfo) or Cryo.None
	end

	local assetsInBundle = {}
	if data.bundledItems then
		for _, bundledItem in data.bundledItems do
			table.insert(assetsInBundle, {
				id = tostring(bundledItem.id),
				name = bundledItem.name,
			})
		end
	end
	bundleInfo.assetsInBundle = assetsInBundle

	return bundleInfo
end

function BundleInfo.fromGetItemDetails(data)
	local bundleInfo = BundleInfo.new()

	bundleInfo.bundleId = tostring(data.Id)
	bundleInfo.owned = data.Owned
	bundleInfo.isForSale = data.IsPurchasable
	bundleInfo.price = data.Price or 0
	bundleInfo.hasResellers = data.HasResellers
	bundleInfo.collectibleItemId = data.CollectibleItemId

	bundleInfo.remaining = data.UnitsAvailableForConsumption
	bundleInfo.collectibleTotalQuantity = data.TotalQuantity
	bundleInfo.collectibleLowestResalePrice = data.LowestResalePrice
	bundleInfo.isOffSale = data.IsOffSale
	bundleInfo.saleLocationType = data.SaleLocationType
	bundleInfo.numFavorites = data.FavoriteCount
	bundleInfo.catalogPriceStatus = data.PriceStatus

	local assetsInBundle = {}
	if data.BundledItems then
		for _, bundledItem in data.BundledItems do
			table.insert(assetsInBundle, {
				id = tostring(bundledItem.Id),
				name = bundledItem.Name,
			})
		end
	end
	bundleInfo.assetsInBundle = assetsInBundle

	return bundleInfo
end

function BundleInfo.fromGetBundleFavoriteCount(bundleId, numFavorites)
	local bundleInfo = BundleInfo.new()
	bundleInfo.bundleId = tostring(bundleId)
	bundleInfo.numFavorites = numFavorites
	return bundleInfo
end

function BundleInfo.fromGetEconomyProductInfo(owned, bundleId, price, isForSale)
	local bundleInfo = BundleInfo.new()
	bundleInfo.bundleId = tostring(bundleId)
	bundleInfo.owned = owned
	bundleInfo.price = price
	bundleInfo.isForSale = isForSale
	return bundleInfo
end

function BundleInfo.fromPurchaseSuccess(bundleId)
	local bundleInfo = BundleInfo.new()
	bundleInfo.bundleId = tostring(bundleId)
	bundleInfo.owned = true
	return bundleInfo
end

function BundleInfo.getSaleDetailsForCollectibles(p)
	local saleDetails = Dash.joinDeep({}, p)
	if p.productType == Constants.ProductType.CollectibleItem then
		local saleLocation = saleDetails.saleLocation
		local v = saleLocation and saleLocation.saleLocationTypeId ~= Constants.SaleLocationType.ShopOnly

		local v2 = saleLocation and saleLocation.saleLocationTypeId ~= Constants.SaleLocationType.ShopAndExperiencesById

		local hasIndex = saleLocation
			and saleLocation.saleLocationTypeId == Constants.SaleLocationType.ShopAndExperiencesById
			and type(saleLocation.universeIds) == "table"
			and table.find(saleLocation.universeIds, game.GameId) ~= nil

		local v3 = saleLocation and saleLocation.saleLocationTypeId ~= Constants.SaleLocationType.ExperiencesDevApiOnly

		saleDetails.isForSale = saleDetails.isForSale and v and (v2 or hasIndex) and v3

		if not p.collectibleIsLimited then
			saleDetails.isForSale = saleDetails.isForSale and not saleDetails.owned
		end
	end
	return saleDetails
end

return BundleInfo