local AvatarExperienceAnalytics = script:FindFirstAncestor("AvatarExperienceAnalytics")
local parent = AvatarExperienceAnalytics.Parent

local UnifiedEventLogEnums = require(script.Parent.UnifiedEventLogEnums)
local MarketplaceUnifiedAction = UnifiedEventLogEnums.MarketplaceUnifiedAction
local unifiedLoggingSurface = require(parent.AvatarExperienceNavigation).Enums.UnifiedLoggingSurface
local UnifiedEventEnums = require(parent.UnifiedEventEnums)
local FFlagUserLibrary = require(parent.SharedFlags).FFlagUserLibrary

local keys = {
	"widgetId",
	"widgetType",
	"assetIds",
	"bundleIds",
	"widgetItemIds",
	"organicResultIds",
	"widgetItemPrice",
	"uiTreatmentType",
	"themeId",
	"widgetItemWearAfterPurchase",
	"widgetItemSaveToMyAvatars",
}
local keys2 = {
	"assetType",
	"bundleType",
	"organicItemPrice",
	"organicItemWearAfterPurchase",
	"organicItemSaveToMyAvatars",
	"organicAssetIds",
	"organicBundleIds",
}

local function isDiscoverySurface(surface) -- 1 equivalent call inferred from this helper
	return surface == unifiedLoggingSurface.DISCOVERY_HOMEPAGE
		or surface == unifiedLoggingSurface.DISCOVERY_SEARCH_RESULTS
		or FFlagUserLibrary and surface == unifiedLoggingSurface.USER_LIBRARY
end

local function isNonEmpty(kind: string?): boolean -- 4 equivalent calls inferred from this helper
	return kind ~= nil and kind ~= ""
end

local function normalizeDiscoveryPurchaseEntity(data)
	local action = data.action
	local flag = action == MarketplaceUnifiedAction.PURCHASE_SUCCESS
		or action == MarketplaceUnifiedAction.PURCHASE_ATTEMPT
	if not flag or not isDiscoverySurface(data.surface) then -- inferred equivalent call
		return data
	end

	local nonEmpty = isNonEmpty(data.widgetId) -- inferred equivalent call
		and isNonEmpty(data.widgetType) -- inferred equivalent call
		and isNonEmpty(data.widgetItemIds) -- inferred equivalent call
		and isNonEmpty(data.requestId) -- inferred equivalent call

	local clone = table.clone(data)
	if nonEmpty then
		for _, key in keys2 do
			clone[key] = nil
		end
	else
		clone.organicItemPrice = clone.organicItemPrice or clone.widgetItemPrice
		clone.organicAssetIds = clone.organicAssetIds or clone.assetIds
		clone.organicBundleIds = clone.organicBundleIds or clone.bundleIds
		if clone.organicItemWearAfterPurchase == nil then
			clone.organicItemWearAfterPurchase = clone.widgetItemWearAfterPurchase
		end
		if clone.organicItemSaveToMyAvatars == nil then
			clone.organicItemSaveToMyAvatars = clone.widgetItemSaveToMyAvatars
		end
		for _, key in keys do
			clone[key] = nil
		end
	end
	return clone
end

return normalizeDiscoveryPurchaseEntity