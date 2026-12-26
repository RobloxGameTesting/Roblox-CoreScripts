local AvatarExperienceAnalytics = script:FindFirstAncestor("AvatarExperienceAnalytics")
local parent = AvatarExperienceAnalytics.Parent

local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local UnifiedEventTypes = require(AvatarExperienceAnalytics.Generated.UnifiedEventTypes)

local function getWidgetAttributionFields(data)
	if data == nil or data.widgetType == nil then
		return nil
	end
	return {
		widgetId = data.widgetId,
		widgetType = data.widgetType,
		widgetItemIds = if data.widgetItemIds then table.concat(data.widgetItemIds, ",") else nil,
		requestId = data.requestId,
		uiTreatmentType = data.uiTreatmentType,
	}
end

return getWidgetAttributionFields