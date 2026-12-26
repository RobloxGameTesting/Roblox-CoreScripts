local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent
local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local normalize = AvatarExperienceCommon.Utils.normalize
local normalizeBoolean = normalize.normalizeBoolean
local normalizeString = normalize.normalizeString
local normalizeNumber = normalize.normalizeNumber
local makeNormalizeTableFn = normalize.makeNormalizeTableFn
local getRawItemLicensingInfo = AvatarExperienceCommon.Utils.getRawItemLicensingInfo

local convertToPascalCase = require(AvatarExperienceCatalog.Utils.convertToPascalCase)
local FFlagAXMarketplaceLicensing = require(parent.AvatarExperienceFlags).FFlagAXMarketplaceLicensing

local ASSET_TYPE_ID_STRING_TO_NAME = require(parent.AvatarExperienceCommon).Constants.ASSET_TYPE_ID_STRING_TO_NAME
local CatalogV2SearchItemDetails = require(AvatarExperienceCatalog.Models.CatalogV2SearchItemDetails)

local list = {
	"BodyParts",
	"Animations",
	"Shoes",
	"DynamicHead",
}

local function normalizeBundledItem(bundledItem) -- 1 equivalent call inferred from this helper
	return {
		Id = normalizeNumber(bundledItem.id),
		Name = normalizeString(bundledItem.name),
		Type = normalizeString(bundledItem.type),
	}
end

local function normalizeBundledItems(bundledItems)
	if typeof(bundledItems) ~= "table" then
		return nil
	end

	local bundledItems2 = {}
	for _, bundledItem in bundledItems do
		table.insert(bundledItems2, normalizeBundledItem(bundledItem)) -- inferred equivalent call
	end

	return bundledItems2
end

local function normalizeTimedOptions(data)
	local timedOptions
	if data.timedOptions then
		timedOptions = {}
		for _, timedOption in data.timedOptions do
			table.insert(timedOptions, {
				days = normalizeNumber(timedOption.days),
				price = normalizeNumber(timedOption.price),
				selected = if timedOption.selected then normalizeBoolean(timedOption.selected) else nil,
				discountInformation = timedOption.discountInformation,
			})
		end
	end
	return timedOptions
end

local function normalizeItem(data)
	if type(data) ~= "table" then
		return nil, "Item must be a table"
	end

	local v = if data.assetType then ASSET_TYPE_ID_STRING_TO_NAME[tostring(data.assetType)] else nil

	local bundleType
	if type(data.bundleType) == "number" then
		bundleType = list[data.bundleType] or tostring(data.bundleType)
	else
		bundleType = data.bundleType
	end

	local rawItemLicensingInfo = getRawItemLicensingInfo(data)

	local v2 = {
		assetType = normalizeString(v),
		bundleType = normalizeString(bundleType),
		bundledItems = normalizeBundledItems(data.bundledItems),
		collectibleItemId = normalizeString(data.collectibleItemId),
		creatorHasVerifiedBadge = normalizeBoolean(data.creatorHasVerifiedBadge),
		creatorName = normalizeString(data.creatorName),
		creatorTargetId = normalizeNumber(data.creatorTargetId),
		creatorType = normalizeString(data.creatorType),
		description = normalizeString(data.description),
		favoriteCount = normalizeNumber(data.favoriteCount),
		hasResellers = normalizeBoolean(data.hasResellers),
		id = normalizeNumber(data.id),
		isRecolorable = normalizeBoolean(data.isRecolorable),
		itemRestrictions = data.itemRestrictions or {},
		itemStatus = data.itemStatus or {},
		itemType = normalizeString(data.itemType),
		lowestPrice = normalizeNumber(data.lowestPrice),
		lowestResalePrice = normalizeNumber(data.lowestResalePrice),
		name = normalizeString(data.name),
		price = normalizeNumber(data.price),
		productId = normalizeNumber(data.productId),
		priceStatus = normalizeString(data.priceStatus),
		saleLocationType = normalizeString(data.saleLocationType),
		totalQuantity = normalizeNumber(data.totalQuantity),
		unitsAvailableForConsumption = normalizeNumber(data.unitsAvailableForConsumption),
		offSaleDeadline = normalizeString(data.offSaleDeadline),
		quantityLimitPerUser = normalizeNumber(data.quantityLimitPerUser),
		isOffSale = normalizeBoolean(data.isOffSale),
		timedOptions = normalizeTimedOptions(data),
		itemLicensingInfo = if FFlagAXMarketplaceLicensing then rawItemLicensingInfo else nil,
	}

	return convertToPascalCase(v2), nil
end

local function normalizeItemsData(items)
	if typeof(items) ~= "table" then
		return nil, nil
	end
	local result = {}
	local list = {}
	for k, item in items do
		local item2, v = normalizeItem(item)
		table.insert(list, v)
		result[k] = item2
	end
	local text
	if next(list) then
		text = table.concat(list, " ")
	end
	return result, text
end

local normalizeTableFn = makeNormalizeTableFn({
	data = normalizeItemsData,
	nextPageCursor = normalizeString,
})

return normalizeTableFn