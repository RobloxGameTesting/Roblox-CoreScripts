local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local React = require(parent.React)
local Cryo = require(parent.Cryo)

local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local AvatarExperienceModel = require(parent.AvatarExperienceModel)
local ItemTypeEnum = AvatarExperienceModel.Enums.ItemTypeEnum

local AvatarExperienceAnalytics = require(parent.AvatarExperienceAnalytics)
local ImpressionEnums = AvatarExperienceAnalytics.Enums.ImpressionEnums
local sendAXCounterV2 = AvatarExperienceAnalytics.sendAXCounterV2

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXDeferLookImpressionsForHydration = AvatarExperienceFlags.FFlagAXDeferLookImpressionsForHydration

local RoactUtils = require(parent.RoactUtils)
local useStore = RoactUtils.Hooks.RoactRodux.useStore

local WidgetListInfoViewModel = require(AvatarExperienceCatalog.Components.ResultsList.WidgetListInfoViewModel)
local selectHydratedWidgetData = require(AvatarExperienceCatalog.State.Selectors.selectHydratedWidgetData)
local Constants = require(AvatarExperienceCatalog.Constants)
local useCatalogPageMonolithDependencies = require(AvatarExperienceCatalog.Providers.useCatalogPageMonolithDependencies)

local function useOnCatalogSortImpressionsDetectedCallback(data)
	local catalogPageMonolithDependencies = useCatalogPageMonolithDependencies()
	local catalogAnalytics = catalogPageMonolithDependencies.catalogAnalytics

	local widgetInfo = data.widgetInfo
	local widgetAnalyticsInfo = data.widgetAnalyticsInfo
	local widgetRow = data.widgetRow
	local itemsPerRow = data.itemsPerRow
	local uiTreatmentType = data.uiTreatmentType

	local store = useStore()

	local id = widgetInfo and widgetInfo.id or ""
	local content = if widgetInfo then widgetInfo.content else nil

	return React.useCallback(
		function(itemPositions)
			local hydratedLooks
			local function getHydratedLooks() -- 1 equivalent call inferred from this helper
				if hydratedLooks ~= nil then
					return hydratedLooks
				end
				local hydratedWidgetData = selectHydratedWidgetData(store:getState())
				hydratedLooks = hydratedWidgetData and hydratedWidgetData[ItemTypeEnum.Look] or false
				return hydratedLooks
			end

			for _, itemPosition in itemPositions do
				local v = content and content[itemPosition] or {}

				local id2 = if v.id ~= nil then tostring(v.id) else nil

				local isLook = v.type == ItemTypeEnum.Look
				local lookType
				if isLook then
					local hydratedLooks2 = getHydratedLooks() -- inferred equivalent call
					local hydratedLook = hydratedLooks2 and hydratedLooks2[id2]
					lookType = if hydratedLook and hydratedLook.lookType then hydratedLook.lookType else nil
				end

				if FFlagAXDeferLookImpressionsForHydration and isLook and lookType == nil then
					sendAXCounterV2(Constants.COUNTERS.LookImpressionMissingLookType)
				end

				local v2 = {
					widgetPosition = widgetRow,
					widgetId = id,
					itemPosition = itemPosition,
					itemId = id2,
					itemType = v.type,
					lookType = lookType,
					widgetAbsPosition = (widgetRow - 1) * itemsPerRow,
					uiTreatmentType = uiTreatmentType,
				}

				catalogAnalytics.widgetInteractionV2(
					Cryo.Dictionary.join(widgetAnalyticsInfo, v2),
					ImpressionEnums.ActionType.ITEM_IMPRESSION
				)
			end
		end,
		{
			id,
			content,
			widgetAnalyticsInfo,
			widgetRow,
			itemsPerRow,
			uiTreatmentType,
			store,
			catalogAnalytics,
		}
	)
end

return useOnCatalogSortImpressionsDetectedCallback