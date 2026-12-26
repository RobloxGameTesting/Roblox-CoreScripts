local AvatarExperienceAnalytics = script:FindFirstAncestor("AvatarExperienceAnalytics")
local parent = AvatarExperienceAnalytics.Parent

local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local Cryo = require(parent.Cryo)
local UnifiedEventEnums = require(parent.UnifiedEventEnums)

local CartIdService = require(AvatarExperienceAnalytics.Lib.CartIdService)

local UnifiedEventLogEnums = require(AvatarExperienceAnalytics.UnifiedEventLogEnums)
local getMarketplaceUnifiedAssetType = require(AvatarExperienceAnalytics.Utils.getMarketplaceUnifiedAssetType)
local getMarketplaceUnifiedBundleType = require(AvatarExperienceAnalytics.Utils.getMarketplaceUnifiedBundleType)
local getWidgetAttributionFields = require(AvatarExperienceAnalytics.Utils.getWidgetAttributionFields)
local FFlagAXUnifiedEventStrictPayloads = require(parent.AvatarExperienceFlags).FFlagAXUnifiedEventStrictPayloads
local UnifiedEventTypes = require(AvatarExperienceAnalytics.Generated.UnifiedEventTypes)

local function appendMISPrefixToCartId(cartId: string): string -- 3 equivalent calls inferred from this helper
	return "MIS_" .. cartId
end

local function getUnifiedEventsForMIS(items, items2, data, data2, action, p, p2, p3)
	local sum = 0
	local itemIds = {}
	local itemIds2 = {}

	local sum2 = 0
	local itemIds3 = {}
	local itemIds4 = {}

	local result = {}

	local result2 = {}

	for _, item in items do
		if data and (data.lookAssetInfos[item.itemId] or data.lookBundleInfos[item.itemId]) then
			if data.lookAssetInfos[item.itemId] then
				table.insert(itemIds, item.itemId)

				sum += item.priceInRobux
			elseif data.lookBundleInfos[item.itemId] then
				table.insert(itemIds2, item.itemId)

				sum += item.priceInRobux
			end
		elseif data2 and (data2.lookAssetInfos[item.itemId] or data2.lookBundleInfos[item.itemId]) then
			if data2.lookAssetInfos[item.itemId] then
				table.insert(itemIds3, item.itemId)

				sum2 += item.priceInRobux
			elseif data2.lookBundleInfos[item.itemId] then
				table.insert(itemIds4, item.itemId)

				sum2 += item.priceInRobux
			end
		else
			local foundItem
			for _, item2 in items2 do
				if item2.itemId == item.itemId and item2.itemType == item.itemType then
					foundItem = item2
					break
				end
			end

			table.insert(result, {
				cartId = appendMISPrefixToCartId(CartIdService.getCartId()), -- inferred equivalent call
				action = action,
				itemId = item.itemId,
				itemType = if item.itemType == "Asset"
					then UnifiedEventLogEnums.MarketplaceUnifiedItemType.ASSET
					else UnifiedEventLogEnums.MarketplaceUnifiedItemType.BUNDLE,
				surface = if FFlagAXUnifiedEventStrictPayloads then p else nil,
				assetType = if item.itemType == "Asset"
					then (if FFlagAXUnifiedEventStrictPayloads then getMarketplaceUnifiedAssetType(item.itemSubType) else item.itemSubType)
					else nil,

				bundleType = if item.itemType == "Bundle"
					then (if FFlagAXUnifiedEventStrictPayloads then getMarketplaceUnifiedBundleType(item.itemSubType) else item.itemSubType)
					else nil,

				widgetId = if foundItem.widgetInfo then foundItem.widgetInfo.widgetId else nil,
				widgetType = if foundItem.widgetInfo then foundItem.widgetInfo.widgetType else nil,
				widgetItemPrice = if foundItem.widgetInfo then item.priceInRobux else nil,
				organicItemPrice = if foundItem.widgetInfo then nil else item.priceInRobux,
				status = item.status,
			})

			local widgetAttributionFields
			if FFlagAXUnifiedEventStrictPayloads then
				widgetAttributionFields = getWidgetAttributionFields(foundItem.widgetInfo)
			end

			if widgetAttributionFields then
				result2[#result] = Cryo.Dictionary.join(widgetAttributionFields, {
					widgetAssetType =
						if item.itemType == "Asset" then getMarketplaceUnifiedAssetType(item.itemSubType) else nil,

					widgetBundleType =
						if item.itemType == "Bundle" then getMarketplaceUnifiedBundleType(item.itemSubType) else nil,
				})
			end
		end
	end

	if #itemIds > 0 or #itemIds2 > 0 then
		local text = if #itemIds > 0 then table.concat(itemIds, ",") else ""
		local text2 = if #itemIds2 > 0 then table.concat(itemIds2, ",") else ""

		local state = {
			cartId = appendMISPrefixToCartId(CartIdService.getCartId()), -- inferred equivalent call
			action = action,
			itemId = data.itemId,
			itemType = UnifiedEventLogEnums.MarketplaceUnifiedItemType.LOOK,
			surface = if FFlagAXUnifiedEventStrictPayloads then p else nil,
		}
		if data.isOrganicLook then
			state.organicAssetIds = text
			state.organicBundleIds = text2
			state.organicItemPrice = sum
		else
			state.assetIds = text
			state.bundleIds = text2
			state.widgetItemPrice = sum
		end

		table.insert(result, state)
		local widgetAttributionFields
		if FFlagAXUnifiedEventStrictPayloads and not data.isOrganicLook then
			widgetAttributionFields = getWidgetAttributionFields(p2)
		end

		if widgetAttributionFields then
			result2[#result] = widgetAttributionFields
		end
	end

	if #itemIds3 > 0 or #itemIds4 > 0 then
		local text = if #itemIds3 > 0 then table.concat(itemIds3, ",") else ""
		local text2 = if #itemIds4 > 0 then table.concat(itemIds4, ",") else ""

		local state = {
			cartId = appendMISPrefixToCartId(CartIdService.getCartId()), -- inferred equivalent call
			action = action,
			itemId = data2.itemId,
			itemType = UnifiedEventLogEnums.MarketplaceUnifiedItemType.LOOK,
			surface = if FFlagAXUnifiedEventStrictPayloads then p else nil,
		}
		if data2.isOrganicLook then
			state.organicAssetIds = text
			state.organicBundleIds = text2
			state.organicItemPrice = sum2
		else
			state.assetIds = text
			state.bundleIds = text2
			state.widgetItemPrice = sum2
		end

		table.insert(result, state)

		local widgetAttributionFields
		if FFlagAXUnifiedEventStrictPayloads and not data2.isOrganicLook then
			widgetAttributionFields = getWidgetAttributionFields(p3)
		end

		if widgetAttributionFields then
			result2[#result] = widgetAttributionFields
		end
	end

	return result, result2
end

return getUnifiedEventsForMIS