local CorePackages = game:GetService("CorePackages")
local Cryo = require(CorePackages.Packages.Cryo)
local Dash = require(CorePackages.Packages.Dash)

local FFlagAXMarketplaceLicensing = require(CorePackages.Workspace.Packages.AvatarExperienceFlags).FFlagAXMarketplaceLicensing

local FFlagAXIaBPlusExclusiveUpsell = require(CorePackages.Workspace.Packages.AvatarExperienceFlags).FFlagAXIaBPlusExclusiveUpsell

local Package = script.Parent.Parent

local MockId = require(Package.MockId)
local Constants = require(Package.Constants)
local AvatarExperienceInspectAndBuy = require(CorePackages.Workspace.Packages.AvatarExperienceInspectAndBuy)
local AvatarExperienceCommon = require(CorePackages.Workspace.Packages.AvatarExperienceCommon)
local ItemRestrictions = AvatarExperienceCommon.Enums.ItemRestrictions
local getRawItemLicensingInfo = AvatarExperienceCommon.Utils.getRawItemLicensingInfo
local parseItemLicensing = AvatarExperienceCommon.Utils.parseItemLicensing

local GetFFlagIBEnableCollectiblesSystemSupport = require(Package.Flags.GetFFlagIBEnableCollectiblesSystemSupport)

local AssetInfo = {}

local function fn(x): number -- 9 equivalent calls inferred from this helper
	return math.round(x * 100) / 100
end

function AssetInfo.new()
	return {}
end

function AssetInfo.mock()
	local assetInfo = AssetInfo.new()

	assetInfo.name = ""
	assetInfo.assetId = MockId()
	assetInfo.assetTypeId = ""
	assetInfo.creatorId = ""
	assetInfo.creatorName = ""
	assetInfo.creatorHasVerifiedBadge = false
	assetInfo.owned = false
	assetInfo.isForSale = false
	assetInfo.description = ""
	assetInfo.price = ""
	assetInfo.productId = ""
	assetInfo.isLimited = false
	assetInfo.isLimitedUnique = if GetFFlagIBEnableCollectiblesSystemSupport() then false else nil
	assetInfo.collectibleIsLimited = if GetFFlagIBEnableCollectiblesSystemSupport() then false else nil

	assetInfo.bundlesAssetIsIn = {}

	assetInfo.parentBundleId = nil
	assetInfo.numFavorites = 0
	assetInfo.minimumMembershipLevel = 0

	assetInfo.collectibleItemId = ""
	assetInfo.collectibleProductId = ""
	assetInfo.collectibleLowestResalePrice = 0
	assetInfo.collectibleLowestAvailableResaleProductId = ""
	assetInfo.collectibleLowestAvailableResaleItemInstanceId = ""
	assetInfo.collectibleQuantityLimitPerUser = 0
	assetInfo.remaining = 0
	assetInfo.creatingUniverseId = nil

	return assetInfo
end

function AssetInfo.fromBulkPurchaseResult(player, p)
	local assetInfo = AssetInfo.new()
	local itemRestrictions = if p and p.itemRestrictions then p.itemRestrictions else {}
	assetInfo.resellableCount = if p and p.resellableCount then p.resellableCount else 0

	if
		player.status == Enum.MarketplaceItemPurchaseStatus.Success
		and player.type == Enum.MarketplaceProductType.AvatarAsset
	then
		assetInfo.owned = true

		if
			itemRestrictions[ItemRestrictions.Collectible]
			or itemRestrictions[ItemRestrictions.Limited]
			or itemRestrictions[ItemRestrictions.LimitedUnique]
		then
			assetInfo.resellableCount += 1
		end
	end
	return assetInfo
end

function AssetInfo.fromAvatarPreviewItem(data)
	local assetInfo = AssetInfo.new()

	assetInfo.name = data.name
	assetInfo.description = data.description
	assetInfo.price = data.priceInRobux
	assetInfo.productId = tostring(data.productId)
	assetInfo.collectibleItemId = data.collectibleItemId
	assetInfo.owned = data.quantityOwned > 0
	assetInfo.resellableCount = data.quantityOwned
	assetInfo.creatorId = tostring(data.creator.id)
	assetInfo.creatorName = data.creator.name
	assetInfo.creatorHasVerifiedBadge = data.creator.hasVerifiedBadge
	assetInfo.assetId = tostring(data.id)
	assetInfo.assetTypeId = tostring(data.assetType)
	assetInfo.productId = tostring(data.productId)
	assetInfo.isForSale = data.isPurchasable
	assetInfo.noPriceStatus = data.noPriceStatus
	assetInfo.meta = data.meta
	if FFlagAXMarketplaceLicensing then
		assetInfo.itemLicensingInfo = parseItemLicensing(getRawItemLicensingInfo(data))
	end
	if FFlagAXIaBPlusExclusiveUpsell then
		assetInfo.isPlusExclusive = data.isPlusExclusive
	end

	if data.itemRestrictions then
		local itemRestrictions = {}
		for _, itemRestriction in data.itemRestrictions do
			itemRestrictions[itemRestriction] = true
		end
		assetInfo.itemRestrictions = itemRestrictions
	end
	return assetInfo
end

function AssetInfo.fromGetProductInfo(data)
	local assetInfo = AssetInfo.new()

	assetInfo.name = data.Name
	assetInfo.description = data.Description
	assetInfo.price = data.PriceInRobux
	assetInfo.productType = data.ProductType
	assetInfo.remaining = data.Remaining
	assetInfo.creatorId = tostring(data.Creator.Id)
	assetInfo.creatorName = data.Creator.Name
	assetInfo.assetId = tostring(data.AssetId)
	assetInfo.assetTypeId = tostring(data.AssetTypeId)
	assetInfo.productId = tostring(data.ProductId)

	assetInfo.isForSale = data.IsForSale
	assetInfo.canBeSoldInThisGame = data.CanBeSoldInThisGame
	assetInfo.saleLocation = data.SaleLocation
	assetInfo.remaining = data.Remaining or 0
	if assetInfo.productType == Constants.ProductType.CollectibleItem then
		assetInfo.collectibleItemId = data.CollectibleItemId or ""
		assetInfo.collectibleProductId = data.CollectibleProductId or ""
		if data.CollectiblesItemDetails then
			assetInfo.collectibleLowestResalePrice = data.CollectiblesItemDetails.CollectibleLowestResalePrice or 0
			assetInfo.collectibleLowestAvailableResaleProductId = data.CollectiblesItemDetails.CollectibleLowestAvailableResaleProductId
				or ""

			assetInfo.collectibleLowestAvailableResaleItemInstanceId = data.CollectiblesItemDetails.CollectibleLowestAvailableResaleItemInstanceId
				or ""

			assetInfo.collectibleQuantityLimitPerUser = data.CollectiblesItemDetails.CollectibleQuantityLimitPerUser
				or 0

			assetInfo.collectibleIsLimited = data.CollectiblesItemDetails.IsLimited
		end
	end

	assetInfo.creatorHasVerifiedBadge = data.Creator.HasVerifiedBadge
	if GetFFlagIBEnableCollectiblesSystemSupport() then
		assetInfo.isLimited = data.IsLimited
		assetInfo.isLimitedUnique = data.IsLimitedUnique
	else
		assetInfo.isLimited = data.IsLimited or data.IsLimitedUnique
	end

	return assetInfo
end

function AssetInfo.fromHumanoidDescription(assetId)
	local assetInfo = AssetInfo.new()

	assetInfo.assetId = tostring(assetId)

	return assetInfo
end

function AssetInfo.fromHumanoidDescriptionAccessory(data)
	local assetInfo = AssetInfo.new()
	assetInfo.assetId = tostring(data.AssetId)

	assetInfo.meta = {}
	assetInfo.meta.position = {
		x = fn(data.Position.X), -- inferred equivalent call
		y = fn(data.Position.Y), -- inferred equivalent call
		z = fn(data.Position.Z), -- inferred equivalent call
	}
	assetInfo.meta.rotation = {
		x = fn(data.Rotation.X), -- inferred equivalent call
		y = fn(data.Rotation.Y), -- inferred equivalent call
		z = fn(data.Rotation.Z), -- inferred equivalent call
	}
	assetInfo.meta.scale = {
		x = fn(data.Scale.X), -- inferred equivalent call
		y = fn(data.Scale.Y), -- inferred equivalent call
		z = fn(data.Scale.Z), -- inferred equivalent call
	}

	if data.IsLayered then
		assetInfo.meta.order = data.Order
	end

	return assetInfo
end

function AssetInfo.fromGetAssetBundles(assetId, bundlesAssetIsIn)
	local assetInfo = AssetInfo.new()
	assetInfo.assetId = tostring(assetId)
	assetInfo.bundlesAssetIsIn = bundlesAssetIsIn
	return assetInfo
end

function AssetInfo.fromGetFavoriteForAsset(assetId: string, isFavorited: boolean)
	local assetInfo = AssetInfo.new()
	assetInfo.assetId = tostring(assetId)
	assetInfo.isFavorited = isFavorited
	return assetInfo
end

function AssetInfo.fromBundleInfo(assetId, data)
	local assetInfo = AssetInfo.new()
	assetInfo.assetId = tostring(assetId)
	assetInfo.parentBundleId = data.bundleId
	assetInfo.bundlesAssetIsIn = { data.bundleId }
	assetInfo.collectibleItemId = data.collectibleItemId
	assetInfo.collectibleProductId = data.collectibleProductId
	assetInfo.collectibleLowestResalePrice = data.collectibleLowestResalePrice
	assetInfo.collectibleLowestAvailableResaleProductId = data.collectibleLowestAvailableResaleProductId
	assetInfo.collectibleLowestAvailableResaleItemInstanceId = data.collectibleLowestAvailableResaleItemInstanceId
	assetInfo.collectibleQuantityLimitPerUser = data.collectibleQuantityLimitPerUser
	assetInfo.collectibleIsLimited = data.collectibleIsLimited

	assetInfo.isForSale = data.isForSale
	assetInfo.remaining = data.remaining

	assetInfo.owned = data.owned
	if not assetInfo.collectibleIsLimited then
		assetInfo.isForSale = assetInfo.isForSale and not assetInfo.owned
	end

	assetInfo.description = data.description or ""
	assetInfo.productType = Constants.ProductType.CollectibleItem

	if data.price then
		assetInfo.price = data.price
	end

	return assetInfo
end

function AssetInfo.fromGetAssetFavoriteCount(assetId, numFavorites)
	local assetInfo = AssetInfo.new()

	assetInfo.assetId = tostring(assetId)
	assetInfo.numFavorites = numFavorites

	return assetInfo
end

function AssetInfo.fromGetEconomyProductInfo(player, owned, price, isForSale, premiumPricing)
	local assetInfo = AssetInfo.new()

	assetInfo.assetId = tostring(player.assetId)
	assetInfo.owned = owned
	if price then
		assetInfo.price = price
	end
	assetInfo.isForSale = isForSale
	assetInfo.premiumPricing = premiumPricing

	return assetInfo
end

function AssetInfo.fromGetItemDetailsV2(data)
	local assetInfo = AssetInfo.new()

	assetInfo.assetId = tostring(data.id)
	assetInfo.isForSale = data.isPurchasable
	assetInfo.price = data.price or 0
	assetInfo.hasResellers = data.hasResellers
	assetInfo.collectibleItemId = data.collectibleItemId

	local itemRestrictions = {}
	if data.itemRestrictions then
		for _, itemRestriction in data.itemRestrictions do
			itemRestrictions[itemRestriction] = true
		end
		assetInfo.itemRestrictions = itemRestrictions
	end

	assetInfo.saleLocationType = data.saleLocationType
	assetInfo.remaining = data.unitsAvailableForConsumption
	assetInfo.collectibleTotalQuantity = data.totalQuantity
	assetInfo.collectibleLowestResalePrice = data.lowestResalePrice
	assetInfo.isOffSale = data.isOffSale
	assetInfo.saleLocationType = data.saleLocationType
	assetInfo.numFavorites = data.favoriteCount
	assetInfo.catalogPriceStatus = data.priceStatus

	assetInfo.timedOptions = data.timedOptions
	local rawItemLicensingInfo = getRawItemLicensingInfo(data)
	if FFlagAXMarketplaceLicensing and rawItemLicensingInfo ~= nil then
		assetInfo.itemLicensingInfo = parseItemLicensing(rawItemLicensingInfo) or Cryo.None
	end

	return assetInfo
end

function AssetInfo.fromGetItemDetails(data)
	local assetInfo = AssetInfo.new()

	assetInfo.assetId = tostring(data.Id)
	assetInfo.owned = data.Owned
	assetInfo.isForSale = data.IsPurchasable
	assetInfo.price = data.Price or 0
	assetInfo.hasResellers = data.HasResellers
	assetInfo.collectibleItemId = data.CollectibleItemId

	local itemRestrictions = {}
	if data.ItemRestrictions then
		for _, itemRestriction in data.ItemRestrictions do
			itemRestrictions[itemRestriction] = true
		end
		assetInfo.itemRestrictions = itemRestrictions
	end

	assetInfo.saleLocationType = data.SaleLocationType
	assetInfo.remaining = data.UnitsAvailableForConsumption
	assetInfo.collectibleTotalQuantity = data.TotalQuantity
	assetInfo.collectibleLowestResalePrice = data.LowestResalePrice
	assetInfo.isOffSale = data.IsOffSale
	assetInfo.saleLocationType = data.SaleLocationType
	assetInfo.numFavorites = data.FavoriteCount
	assetInfo.catalogPriceStatus = data.PriceStatus

	assetInfo.creatingUniverseId = data.CreatingUniverseId

	return assetInfo
end

function AssetInfo.fromPurchaseSuccess(assetId)
	local assetInfo = AssetInfo.new()
	assetInfo.assetId = tostring(assetId)
	assetInfo.owned = true
	return assetInfo
end

function AssetInfo.fromGetVersionInfo(assetId, version)
	local assetInfo = AssetInfo.new()

	assetInfo.assetId = tostring(assetId)
	if version.creatingUniverseId then
		assetInfo.creatingUniverseId = tostring(version.creatingUniverseId)
	else
		assetInfo.creatingUniverseId = nil
	end

	return assetInfo
end

function AssetInfo.getSaleDetailsForCollectibles(data)
	local saleDetails = Dash.joinDeep({}, data)
	local saleLocation = data.saleLocation
	if data.productType == Constants.ProductType.CollectibleItem then
		local v = saleLocation and saleLocation.SaleLocationType ~= Constants.SaleLocationType.ShopOnly

		local v2 = saleLocation and saleLocation.SaleLocationType ~= Constants.SaleLocationType.ShopAndExperiencesById

		local hasIndex = saleLocation
			and saleLocation.SaleLocationType == Constants.SaleLocationType.ShopAndExperiencesById
			and type(saleLocation.UniverseIds) == "table"
			and table.find(saleLocation.UniverseIds, game.GameId) ~= nil

		local v3 = saleLocation and saleLocation.SaleLocationType ~= Constants.SaleLocationType.ExperiencesDevApiOnly

		saleDetails.isForSale = data.isForSale and data.canBeSoldInThisGame and v and (v2 or hasIndex) and v3

		if not data.collectibleIsLimited then
			saleDetails.isForSale = saleDetails.isForSale and not saleDetails.owned
		end
	else
		saleDetails.isForSale = data.isForSale and data.canBeSoldInThisGame
		if data.canBeSoldInThisGame == nil then
			saleDetails.isForSale = data.isForSale
		end
	end
	return saleDetails
end

return AssetInfo