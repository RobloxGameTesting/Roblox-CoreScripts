local AvatarExperienceAnalytics = script:FindFirstAncestor("AvatarExperienceAnalytics")
local parent = AvatarExperienceAnalytics.Parent

local Cryo = require(parent.Cryo)
local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local AvatarExperienceModel = require(parent.AvatarExperienceModel)
local ItemTypeEnum = AvatarExperienceModel.Enums.ItemTypeEnum

local UnifiedEventTypes = require(AvatarExperienceAnalytics.Generated.UnifiedEventTypes)
local getMarketplaceUnifiedItemType = require(AvatarExperienceAnalytics.Utils.getMarketplaceUnifiedItemType)
local getMarketplaceUnifiedLookType = require(AvatarExperienceAnalytics.Utils.getMarketplaceUnifiedLookType)
local getMarketplaceUnifiedAssetType = require(AvatarExperienceAnalytics.Utils.getMarketplaceUnifiedAssetType)
local getMarketplaceUnifiedBundleType = require(AvatarExperienceAnalytics.Utils.getMarketplaceUnifiedBundleType)
local getItemSelectionAction = require(AvatarExperienceAnalytics.Utils.getItemSelectionAction)
local getTimedOptionForItemData = require(AvatarExperienceAnalytics.Utils.getTimedOptionForItemData)
local UnifiedEventLoggingUtils = require(AvatarExperienceAnalytics.Utils.UnifiedEventLoggingUtils)

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXUnifiedEventStrictPayloads = AvatarExperienceFlags.FFlagAXUnifiedEventStrictPayloads

local FFlagAXEditorRecommendedItemsUnifiedImpressions = AvatarExperienceFlags.FFlagAXEditorRecommendedItemsUnifiedImpressions

local function joinIds(ids): string? -- 4 equivalent calls inferred from this helper
	return if ids then table.concat(ids, ",") else nil
end

local function isReadyToLog(data): boolean
	local itemType = data.itemType
	local itemData = data.itemData
	local lookData = data.lookData
	local hydratedContent = data.hydratedContent

	local price, hasItemId, hasAssetType

	if data.widgetAnalyticsInfo then
		if itemType == ItemTypeEnum.Look then
			price = if lookData then lookData.totalPrice ~= nil else false
		else
			price = if hydratedContent then hydratedContent.price ~= nil else false
		end
		hasItemId = data.widgetAnalyticsInfo.itemId ~= nil
		hasAssetType = true
	elseif data.isOrganic then
		if itemType == ItemTypeEnum.Look then
			price = if lookData then lookData.totalPrice ~= nil else false
			hasItemId = data.itemId ~= nil
			hasAssetType = true
		else
			price = if itemData then itemData.lowestPrice ~= nil or itemData.priceInRobux ~= nil else false
			hasItemId = data.itemId ~= nil
			if itemData then
				hasAssetType = itemData.assetType ~= nil
					or itemData.bundleType ~= nil and itemData.bundleType ~= "AvatarAnimations"
			else
				hasAssetType = false
			end
		end
	end
	return price == true and hasItemId == true and hasAssetType == true
end

local function buildFields(data)
	local itemData = data.itemData
	local lookData = data.lookData
	local hydratedContent = data.hydratedContent
	local assetAndBundleIds = data.assetAndBundleIds
	local isOrganic = data.isOrganic
	local widgetAnalyticsInfo = data.widgetAnalyticsInfo

	local widgetAnalyticsInfo2 = widgetAnalyticsInfo or {
		itemId = if FFlagAXUnifiedEventStrictPayloads and data.itemId ~= nil then tostring(data.itemId) else data.itemId,
		assetType = if itemData
			then (if FFlagAXUnifiedEventStrictPayloads then getMarketplaceUnifiedAssetType(itemData.assetType) else itemData.assetType)
			else nil,

		bundleType = if itemData
			then (if FFlagAXUnifiedEventStrictPayloads then getMarketplaceUnifiedBundleType(itemData.bundleType) else itemData.bundleType)
			else nil,

		gridPositionRow = data.gridPositionRow,
		gridPositionColumn = data.gridPositionColumn,

		itemPosition = data.itemPosition,
	}

	local v = {
		itemType = getMarketplaceUnifiedItemType(data.itemType),
		action = getItemSelectionAction(data.isSelected == true),
		category = data.impressionsCategory,
		subcategory = data.impressionsSubcategory,
		taxonomyId = data.impressionsTaxonomyId,

		section = if FFlagAXEditorRecommendedItemsUnifiedImpressions then data.section else nil,
		gridPositionRow = if FFlagAXUnifiedEventStrictPayloads and widgetAnalyticsInfo2.gridPositionRow == nil
			then data.gridPositionRow
			else nil,

		gridPositionColumn = if FFlagAXUnifiedEventStrictPayloads and widgetAnalyticsInfo2.gridPositionColumn == nil
			then data.gridPositionColumn
			else nil,

		assetIds = if widgetAnalyticsInfo and assetAndBundleIds
			then (if FFlagAXUnifiedEventStrictPayloads then joinIds(assetAndBundleIds.assetIds) else assetAndBundleIds.assetIds) -- inferred equivalent call
			else nil,

		bundleIds = if widgetAnalyticsInfo and assetAndBundleIds
			then (if FFlagAXUnifiedEventStrictPayloads then joinIds(assetAndBundleIds.bundleIds) else assetAndBundleIds.bundleIds) -- inferred equivalent call
			else nil,

		organicAssetIds = if isOrganic and assetAndBundleIds
			then (if FFlagAXUnifiedEventStrictPayloads then joinIds(assetAndBundleIds.assetIds) else assetAndBundleIds.assetIds) -- inferred equivalent call
			else nil,

		organicBundleIds = if isOrganic and assetAndBundleIds
			then (if FFlagAXUnifiedEventStrictPayloads then joinIds(assetAndBundleIds.bundleIds) else assetAndBundleIds.bundleIds) -- inferred equivalent call
			else nil,

		organicLookType = if isOrganic and lookData and lookData.lookType
			then (if FFlagAXUnifiedEventStrictPayloads then getMarketplaceUnifiedLookType(lookData.lookType) else UnifiedEventLoggingUtils.formatLookTypeAttribute(lookData.lookType))
			else nil,

		widgetLookType = if lookData and lookData.lookType and not isOrganic
			then (if FFlagAXUnifiedEventStrictPayloads then getMarketplaceUnifiedLookType(lookData.lookType) else UnifiedEventLoggingUtils.formatLookTypeAttribute(lookData.lookType))
			else nil,

		organicItemPrice = if isOrganic
			then (if lookData then lookData.totalPrice elseif itemData then itemData.lowestPrice or itemData.priceInRobux else nil)
			else nil,

		widgetItemPrice = if widgetAnalyticsInfo
			then (if lookData then lookData.totalPrice elseif hydratedContent then hydratedContent.price else nil)
			else nil,

		organicTimedOption = if isOrganic and itemData then getTimedOptionForItemData(itemData) else nil,
		widgetTimedOption = if not isOrganic and itemData then getTimedOptionForItemData(itemData) else nil,
		widgetAssetType = if not isOrganic and itemData
			then (if FFlagAXUnifiedEventStrictPayloads then getMarketplaceUnifiedAssetType(itemData.assetType) else itemData.assetType)
			else nil,

		widgetBundleType = if not isOrganic and itemData
			then (if FFlagAXUnifiedEventStrictPayloads then getMarketplaceUnifiedBundleType(itemData.bundleType) else itemData.bundleType)
			else nil,
	}

	return (Cryo.Dictionary.join(widgetAnalyticsInfo2, v))
end

local function getCatalogItemUnifiedLoggingFields(data)
	if not isReadyToLog(data) then
		return nil
	end

	return buildFields(data)
end

return getCatalogItemUnifiedLoggingFields