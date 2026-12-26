local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local React = require(parent.React)
local Cryo = require(parent.Cryo)
local AppCommonLib = require(parent.AppCommonLib)

local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local AvatarExperienceAnalytics = require(parent.AvatarExperienceAnalytics)

local SeenImpressionsStore = AvatarExperienceAnalytics.Store.SeenImpressionsStore
local Category = SeenImpressionsStore.Category

local useOnRequestImpressionsSignal = require(AvatarExperienceCatalog.Components.Hooks.useOnRequestImpressionsSignal)

local function useWidgetItemImpressions(data)
	local onRequestImpressionsSignal = useOnRequestImpressionsSignal()

	local widgetId = data.widgetId
	local content = data.content
	local widgetRow = data.widgetRow
	local itemsPerRow = data.itemsPerRow
	local widgetAnalyticsInfo = data.widgetAnalyticsInfo
	local uiTreatmentType = data.uiTreatmentType
	local reportItemImpression = data.reportItemImpression
	local buildItemImpressionInfo = data.buildItemImpressionInfo

	local onImpressionsDetected = React.useCallback(
		function(itemPositions)
			for _, itemPosition in itemPositions do
				local text = widgetId .. "_" .. itemPosition
				if SeenImpressionsStore.hasSeen(Category.WidgetItems, text) then
					continue
				end

				local v = content[itemPosition] or {}
				local v2

				if buildItemImpressionInfo then
					v2 = buildItemImpressionInfo(v, itemPosition)
				else
					local id = if v.id ~= nil then tostring(v.id) else nil
					v2 = Cryo.Dictionary.join(widgetAnalyticsInfo, {
						widgetPosition = widgetRow,
						widgetId = widgetId,
						itemPosition = itemPosition,
						itemId = id,
						itemType = v.type,
						widgetAbsPosition = (widgetRow - 1) * itemsPerRow,
						uiTreatmentType = uiTreatmentType,
					})
				end
				reportItemImpression(v2)
				SeenImpressionsStore.markSeen(Category.WidgetItems, text)
			end
		end,
		{
			widgetId,
			content,
			widgetRow,
			itemsPerRow,
			widgetAnalyticsInfo,
			uiTreatmentType,
			reportItemImpression,
			buildItemImpressionInfo,
		}
	)

	return {
		onRequestImpressionsSignal = onRequestImpressionsSignal,
		onImpressionsDetected = onImpressionsDetected,
	}
end

return useWidgetItemImpressions