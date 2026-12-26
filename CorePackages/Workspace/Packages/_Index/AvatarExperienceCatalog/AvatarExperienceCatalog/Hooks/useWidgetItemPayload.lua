local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local React = require(parent.React)
local Cryo = require(parent.Cryo)
local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local AvatarExperienceAnalytics = require(parent.AvatarExperienceAnalytics)
local FFlagAXUnifiedEventStrictPayloads = require(parent.AvatarExperienceFlags).FFlagAXUnifiedEventStrictPayloads

local function useWidgetItemPayload(data)
	return React.useMemo(
		function()
			return Cryo.Dictionary.join(data.widgetAnalyticsInfo or {}, {
				action = data.action,
				itemId = data.itemId,
				itemType = data.itemType,
				itemPosition = data.itemPosition,
				gridPositionRow = data.gridPositionRow,
				gridPositionColumn = data.gridPositionColumn,
				uiTreatmentType = data.uiTreatmentType,
				themeId = data.themeId,
				category = data.category,
				subcategory = data.subcategory,
				taxonomyId = data.taxonomyId,
				widgetItemPrice = data.widgetItemPrice,
				widgetTimedOption = data.widgetTimedOption,
				widgetAssetType = if FFlagAXUnifiedEventStrictPayloads
					then AvatarExperienceAnalytics.Utils.getMarketplaceUnifiedAssetType(data.widgetAssetType)
					else data.widgetAssetType,
				widgetBundleType = if FFlagAXUnifiedEventStrictPayloads
					then AvatarExperienceAnalytics.Utils.getMarketplaceUnifiedBundleType(data.widgetBundleType)
					else data.widgetBundleType,
				widgetLookType = data.widgetLookType,
				assetIds = data.assetIds,
				bundleIds = data.bundleIds,
			})
		end,
		{
			data.action,
			data.widgetAnalyticsInfo,
			data.itemId,
			data.itemType,
			data.itemPosition,
			data.gridPositionRow,
			data.gridPositionColumn,
			data.uiTreatmentType,
			data.themeId,
			data.category,
			data.subcategory,
			data.taxonomyId,
			data.widgetItemPrice,
			data.widgetTimedOption,
			data.widgetAssetType,
			data.widgetBundleType,
			data.widgetLookType,
			data.assetIds,
			data.bundleIds,
		}
	)
end

return useWidgetItemPayload