local AvatarExperienceAnalytics = script:FindFirstAncestor("AvatarExperienceAnalytics")
local parent = AvatarExperienceAnalytics.Parent

local UnifiedEventLogEnums = require(script.Parent.UnifiedEventLogEnums)
local UnifiedEventTypes = require(script.Parent.Generated.UnifiedEventTypes)
local UnifiedEventEnums = require(parent.UnifiedEventEnums)
local MarketplaceUnifiedAction = UnifiedEventLogEnums.MarketplaceUnifiedAction
local MarketplaceUnifiedItemType = UnifiedEventLogEnums.MarketplaceUnifiedItemType
local WidgetUiTreatment = UnifiedEventLogEnums.WidgetUiTreatment

local AvatarExperienceNavigation = require(parent.AvatarExperienceNavigation)
local UnifiedLoggingSurface = AvatarExperienceNavigation.Enums.UnifiedLoggingSurface

local sendAXCounterV2 = require(script.Parent.sendAXCounterV2)

local FFlagAXUnifiedImpressionsOnThumbnail = require(parent.AvatarExperienceFlags).FFlagAXUnifiedImpressionsOnThumbnail
local FFlagAXFixHomeAvatarsUnifiedPurchase = require(parent.SharedFlags).FFlagAXFixHomeAvatarsUnifiedPurchase
local FFlagAXEnableUnifiedLoggingAvatarMoment = require(parent.SharedFlags).FFlagAXEnableUnifiedLoggingAvatarMoment
local FFlagUserLibrary = require(parent.SharedFlags).FFlagUserLibrary
local FFlagAXUnifiedEventCounters = require(parent.AvatarExperienceFlags).FFlagAXUnifiedEventCounters

local defineFastFlag = game:DefineFastFlag("AXSendPurchaseAttempt", false)

local defineFastFlag2 = game:DefineFastFlag("AXUnifiedFilterWidgetLoadedAndUIImpression", false)
local defineFastFlag3 = game:DefineFastFlag("AXAlignUnifiedFilterSearchKeyword", false)

local AXUnifiedEventFilter = {}

local config = {
	AssetTypeIdStringToName = {},
	BundleTypeIdStringToName = {},
}
local enumItems = Enum.BundleType:GetEnumItems()
for _, enumItem in enumItems do
	config.BundleTypeIdStringToName[tostring(enumItem.Value)] = enumItem.Name
end

local avatarAssetTypeEnumItems = Enum.AvatarAssetType:GetEnumItems()
for _, enumItem in avatarAssetTypeEnumItems do
	config.AssetTypeIdStringToName[tostring(enumItem.Value)] = enumItem.Name
end

function AXUnifiedEventFilter.hasOrganicData(data): boolean
	if
		data.assetType
		or data.bundleType
		or data.organicItemPrice
		or data.organicItemWearAfterPurchase
		or data.organicItemSaveToMyAvatars
		or data.organicAssetIds
		or data.organicBundleIds
	then
		return true
	end

	return false
end

function AXUnifiedEventFilter.hasWidgetData(data): boolean
	if
		data.widgetId
		or data.widgetType
		or data.assetIds
		or data.bundleIds
		or data.widgetItemIds
		or data.organicResultIds
		or data.widgetItemPrice
		or data.uiTreatmentType
		or data.themeId
		or data.widgetItemWearAfterPurchase
		or data.widgetItemSaveToMyAvatars
	then
		return true
	end

	return false
end

function AXUnifiedEventFilter.hasUiElementData(data): boolean
	if data.elementName then
		return true
	end

	return false
end

function AXUnifiedEventFilter.hasItemId(p): boolean
	local action = p.action
	local itemId = p.itemId
	if FFlagAXEnableUnifiedLoggingAvatarMoment and action == MarketplaceUnifiedAction.PAGE_EXIT then
		return true
	end

	if
		action == MarketplaceUnifiedAction.UNDEFINED_ACTION
		or action == MarketplaceUnifiedAction.UI_ELEMENT_CLICK
		or action == MarketplaceUnifiedAction.PAGE_VIEW
		or action == MarketplaceUnifiedAction.WIDGET_IMPRESSION
		or defineFastFlag2
			and (
				action == MarketplaceUnifiedAction.UI_ELEMENT_IMPRESSION
				or action == MarketplaceUnifiedAction.WIDGET_LOADED
			)
	then
		return true
	end

	return itemId ~= nil and itemId ~= ""
end

function AXUnifiedEventFilter.hasValidItemType(p): boolean
	local itemType = p.itemType

	if itemType == MarketplaceUnifiedItemType.UNDEFINED_ITEM_TYPE or itemType == nil then
		local action = p.action
		if FFlagAXEnableUnifiedLoggingAvatarMoment and action == MarketplaceUnifiedAction.PAGE_EXIT then
			return true
		end
		if defineFastFlag2 then
			return action == MarketplaceUnifiedAction.UI_ELEMENT_CLICK
				or action == MarketplaceUnifiedAction.UI_ELEMENT_IMPRESSION
				or action == MarketplaceUnifiedAction.PAGE_VIEW
				or action == MarketplaceUnifiedAction.WIDGET_IMPRESSION
				or action == MarketplaceUnifiedAction.WIDGET_LOADED
		end
		return action == MarketplaceUnifiedAction.UI_ELEMENT_CLICK
			or action == MarketplaceUnifiedAction.PAGE_VIEW
			or action == MarketplaceUnifiedAction.WIDGET_IMPRESSION
	end
	return itemType == MarketplaceUnifiedItemType.ASSET
		or itemType == MarketplaceUnifiedItemType.BUNDLE
		or itemType == MarketplaceUnifiedItemType.LOOK
end

function AXUnifiedEventFilter.hasValidAction(p): boolean
	local action = p.action
	return action ~= nil and action ~= MarketplaceUnifiedAction.UNDEFINED_ACTION
end

function AXUnifiedEventFilter.hasValidSurface(p): boolean
	local surface = p.surface
	return surface ~= nil and surface ~= UnifiedLoggingSurface.UNDEFINED_SURFACE
end

function AXUnifiedEventFilter.hasRequestIdForWidgetLog(data): boolean
	if AXUnifiedEventFilter.hasWidgetData(data) then
		return data.requestId ~= nil and data.requestId ~= ""
	end

	return true
end

function AXUnifiedEventFilter.hasValidSizeAndPosition(options): boolean
	local action = options.action
	if
		FFlagAXFixHomeAvatarsUnifiedPurchase
		and action == MarketplaceUnifiedAction.PURCHASE_SUCCESS
		and (
			options.surface == UnifiedLoggingSurface.DISCOVERY_HOMEPAGE
			or options.surface == UnifiedLoggingSurface.DISCOVERY_SEARCH_RESULTS
			or FFlagUserLibrary and options.surface == UnifiedLoggingSurface.USER_LIBRARY
		)
	then
		return true
	end

	if
		FFlagAXEnableUnifiedLoggingAvatarMoment
		and action == MarketplaceUnifiedAction.PURCHASE_SUCCESS
		and options.surface == UnifiedLoggingSurface.SHOP_AVATAR_MOMENT
	then
		return true
	end

	if
		action == MarketplaceUnifiedAction.ITEM_IMPRESSION
		or action == MarketplaceUnifiedAction.ITEM_SELECTED
		or action == MarketplaceUnifiedAction.ITEM_DESELECTED
		or action == MarketplaceUnifiedAction.PURCHASE_SUCCESS
	then
		local screenSizeWidth = options.screenSizeWidth or 0
		local screenSizeHeight = options.screenSizeHeight or 0
		local flag = screenSizeWidth > 0 and screenSizeHeight > 0

		local elementSizeWidth = options.elementSizeWidth or 0
		local elementSizeHeight = options.elementSizeHeight or 0
		local flag2 = elementSizeWidth > 0 and elementSizeHeight > 0

		local gridPositionRow = options.gridPositionRow or 0
		local gridPositionColumn = options.gridPositionColumn or 0
		local flag3 = gridPositionRow > 0 and gridPositionColumn > 0

		return flag and flag2 and flag3
	elseif action == MarketplaceUnifiedAction.WIDGET_IMPRESSION then
		local gridPositionRow = options.gridPositionRow or 0
		local gridPositionColumn = options.gridPositionColumn or 0
		return gridPositionRow > 0 and gridPositionColumn == 1
	end

	return true
end

function AXUnifiedEventFilter.hasValidFilter(data)
	local surface = data.surface
	local keyword = data.keyword
	local category = data.category
	local subcategory = data.subcategory
	local filterPriceMin = data.filterPriceMin
	local filterPriceMax = data.filterPriceMax
	local filterPrice = data.filterPrice
	local filterCreatorsName = data.filterCreatorsName
	local filterCreators = data.filterCreators

	if defineFastFlag3 and keyword ~= nil then
		if keyword == "" then
			return false
		end

		if
			data.action == MarketplaceUnifiedAction.PURCHASE_ATTEMPT
			or data.action == MarketplaceUnifiedAction.PURCHASE_SUCCESS
		then
			return true
		end

		return surface == UnifiedLoggingSurface.SEARCH_RESULTS or surface == UnifiedLoggingSurface.ITEM_DETAILS
	end

	local v = true
	if category ~= nil and category ~= "" then
		if subcategory ~= nil and subcategory == "" then
			v = false
		end
	elseif not FFlagAXUnifiedImpressionsOnThumbnail then
		v = data.action == MarketplaceUnifiedAction.WIDGET_IMPRESSION
			or data.action == MarketplaceUnifiedAction.UI_ELEMENT_CLICK
			or data.action == MarketplaceUnifiedAction.PAGE_VIEW
			or data.action == MarketplaceUnifiedAction.PURCHASE_ATTEMPT
			or FFlagAXEnableUnifiedLoggingAvatarMoment and data.action == MarketplaceUnifiedAction.PAGE_EXIT
	end

	local flag = true
	if not defineFastFlag3 and (keyword or surface == UnifiedLoggingSurface.SEARCH_RESULTS) then
		flag = surface == UnifiedLoggingSurface.SEARCH_RESULTS and keyword ~= nil and keyword ~= ""
	end

	local flag2 = true
	if filterPriceMin and filterPriceMin ~= "" or filterPriceMax and filterPriceMax ~= "" then
		flag2 = filterPrice == UnifiedEventLogEnums.FiltersPrice.PRICE_RANGE
	end

	local flag3 = true
	if filterCreatorsName and filterCreatorsName ~= "" then
		flag3 = filterCreators == UnifiedEventLogEnums.FiltersCreators.CREATORS_BY_USERNAME
	end

	return flag and v and flag2 and flag3
end

local function isValidPrice(itemPrice): boolean -- 2 equivalent calls inferred from this helper
	local number = tonumber(itemPrice)
	return number ~= nil and number >= 0
end

function AXUnifiedEventFilter.hasValidEntityData(data)
	if data.surface == UnifiedLoggingSurface.CUSTOMIZE then
		return true
	end

	if defineFastFlag and data.action == MarketplaceUnifiedAction.PURCHASE_ATTEMPT then
		return true
	end

	local count = 0
	local organicData = AXUnifiedEventFilter.hasOrganicData(data)
	local widgetData = AXUnifiedEventFilter.hasWidgetData(data)
	local uiElementData = AXUnifiedEventFilter.hasUiElementData(data)

	if organicData then
		count += 1
	end
	if widgetData then
		count += 1
	end
	if uiElementData then
		count += 1
	end

	if count ~= 1 then
		return false
	elseif organicData then
		local v
		if FFlagAXUnifiedEventCounters then
			v = isValidPrice(data.organicItemPrice) -- inferred equivalent call
		else
			v = data.organicItemPrice ~= nil and data.organicItemPrice >= 0
		end
		if not v then
			return false
		end

		if data.itemType == MarketplaceUnifiedItemType.LOOK then
			if data.action == MarketplaceUnifiedAction.PURCHASE_ATTEMPT then
				return true
			end
			local v2 = data.organicAssetIds and data.organicAssetIds ~= "" or false
			local v3 = data.organicBundleIds and data.organicBundleIds ~= "" or false
			return v2 or v3
		end

		local v2 = data.assetType and config.AssetTypeIdStringToName[tostring(data.assetType)] ~= nil
		local v3 = data.bundleType and config.BundleTypeIdStringToName[tostring(data.bundleType)] ~= nil

		if not v2 and not v3 then
			return false
		end

		return true
	elseif widgetData then
		local flag = data.widgetId ~= nil and data.widgetId ~= ""
		local flag2 = data.widgetType ~= nil and data.widgetType ~= ""
		local v = data.widgetItemIds and data.widgetItemIds ~= "" or false

		local v2 = data.assetIds and data.assetIds ~= "" or false
		local v3 = data.bundleIds and data.bundleIds ~= "" or false

		local v4 = data.itemType ~= MarketplaceUnifiedItemType.LOOK
			or data.action == MarketplaceUnifiedAction.PURCHASE_ATTEMPT
			or v2
			or v3

		local v5 = data.uiTreatmentType and data.uiTreatmentType ~= WidgetUiTreatment.UNKNOWN_WIDGET_UI or false

		local isThemedAvatarItemsWidget = data.widgetType == "ThemedAvatarItemsWidget"
		local flag3 = data.themeId ~= nil and data.themeId ~= ""
		local v6 = not isThemedAvatarItemsWidget or flag3

		local v7
		if FFlagAXUnifiedEventCounters then
			v7 = isValidPrice(data.widgetItemPrice) -- inferred equivalent call
		else
			v7 = data.widgetItemPrice ~= nil and data.widgetItemPrice >= 0
		end

		if data.action == MarketplaceUnifiedAction.WIDGET_IMPRESSION then
			v7 = true
		end

		return flag and flag2 and v and v4 and v5 and v6 and v7
	elseif uiElementData then
		return data.elementName ~= nil and data.elementName ~= ""
	end

	return false
end

function AXUnifiedEventFilter.filter(p, p2)
	local itemId = AXUnifiedEventFilter.hasItemId(p)
	local validItemType = AXUnifiedEventFilter.hasValidItemType(p)
	local validAction = AXUnifiedEventFilter.hasValidAction(p)
	local validSurface = AXUnifiedEventFilter.hasValidSurface(p)
	local requestIdForWidgetLog = AXUnifiedEventFilter.hasRequestIdForWidgetLog(p)
	local validSizeAndPosition = AXUnifiedEventFilter.hasValidSizeAndPosition(p)
	local validFilter = AXUnifiedEventFilter.hasValidFilter(p)
	local validEntityData = AXUnifiedEventFilter.hasValidEntityData(p)
	local success = itemId
		and validItemType
		and validAction
		and validSurface
		and requestIdForWidgetLog
		and validSizeAndPosition
		and validFilter
		and validEntityData

	if FFlagAXUnifiedEventCounters and p2 ~= nil and p2.skipReporting then
		return success
	end

	if not success then
		local text = ""
		if not itemId then
			text ..= "hasItemId "
		end
		if not validItemType then
			text ..= "hasValidItemType "
		end
		if not validAction then
			text ..= "hasValidAction "
		end
		if not validSurface then
			text ..= "hasValidSurface "
		end
		if not requestIdForWidgetLog then
			text ..= "hasRequestIdForWidgetLog "
		end
		if not validSizeAndPosition then
			text ..= "hasValidSizeAndPosition "
		end
		if not validFilter then
			text ..= "hasValidFilter "
		end
		if not validEntityData then
			text ..= "hasValidEntityData "
		end

		if p.action == MarketplaceUnifiedAction.ITEM_IMPRESSION then
			warn("Failed to send unified impression event. Failing Check(s): " .. text)
		elseif p.action == MarketplaceUnifiedAction.ITEM_SELECTED then
			warn("Failed to send unified click event. Failing Check(s): " .. text)
		elseif p.action == MarketplaceUnifiedAction.PURCHASE_SUCCESS then
			warn("Failed to send unified purchase event. Failing Check(s): " .. text)
		else
			warn("Failed to send unified event. Failing Check(s): " .. text)
		end
	end

	sendAXCounterV2("AXUnifiedFilter", {
		success = tostring(success),
		action = tostring(p.action or MarketplaceUnifiedAction.UNDEFINED_ACTION),
		surface = tostring(p.surface or UnifiedLoggingSurface.UNDEFINED_SURFACE),
		hasItemId = tostring(itemId),
		hasValidItemType = tostring(validItemType),
		hasValidAction = tostring(validAction),
		hasValidSurface = tostring(validSurface),
		hasRequestIdForWidgetLog = tostring(requestIdForWidgetLog),
		hasValidSizeAndPosition = tostring(validSizeAndPosition),
		hasValidFilter = tostring(validFilter),
		hasValidEntityData = tostring(validEntityData),
	})

	return success
end

return AXUnifiedEventFilter