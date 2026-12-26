local AvatarExperienceAnalytics = script:FindFirstAncestor("AvatarExperienceAnalytics")
local parent = AvatarExperienceAnalytics.Parent

local AvatarExperienceModel = require(parent.AvatarExperienceModel)
local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local UnifiedEventEnums = require(parent.UnifiedEventEnums)

local FFlagAXDeferWidgetLoadedUntilMarketplaceEntered = AvatarExperienceFlags.FFlagAXDeferWidgetLoadedUntilMarketplaceEntered
local FFlagAXLimitWidgetLoadedItemCount = AvatarExperienceFlags.FFlagAXLimitWidgetLoadedItemCount
local FIntAXWidgetLoadedItemCountLimit = AvatarExperienceFlags.FIntAXWidgetLoadedItemCountLimit
local FFlagAXUnifiedEventCounters = AvatarExperienceFlags.FFlagAXUnifiedEventCounters

local UnifiedEventLogEnums = require(script.Parent.UnifiedEventLogEnums)
local sendUnifiedEventLog = require(script.Parent.sendUnifiedEventLog)
local getUnifiedDeferredEventStore = require(script.Parent.Store.getUnifiedDeferredEventStore)

local WIDGET_LOADED = UnifiedEventLogEnums.MarketplaceUnifiedAction.WIDGET_LOADED

local function logWidgetLoaded(items, requestId: string, callback)
	if FFlagAXDeferWidgetLoadedUntilMarketplaceEntered then
		local unifiedDeferredEventStore = getUnifiedDeferredEventStore(false)
		if not unifiedDeferredEventStore.isEntered(false) then
			unifiedDeferredEventStore.enqueue(WIDGET_LOADED, function()
				logWidgetLoaded(items, requestId, if FFlagAXUnifiedEventCounters then callback else nil)
			end)
			return
		end
	end

	local v = if FFlagAXUnifiedEventCounters and callback ~= nil then callback() else nil

	for gridPositionRow, item in items do
		local list = {}
		local list2 = {}
		local list3 = {}
		if item.content then
			for _, v2 in item.content do
				if FFlagAXLimitWidgetLoadedItemCount and #list3 >= FIntAXWidgetLoadedItemCountLimit then
					break
				end
				if v2.type == "Asset" then
					table.insert(list, v2.id)
				elseif v2.type == "Bundle" then
					table.insert(list2, v2.id)
				end
				table.insert(list3, v2.id)
			end
		end

		sendUnifiedEventLog({
			action = UnifiedEventLogEnums.MarketplaceUnifiedAction.WIDGET_LOADED,
			surface = if FFlagAXUnifiedEventCounters then v else nil,
			requestId = requestId,
			widgetId = item.id,
			widgetType = item.type,
			themeId = item.tagId,
			gridPositionRow = gridPositionRow,
			gridPositionColumn = 1,
			assetIds = table.concat(list, ","),
			bundleIds = table.concat(list2, ","),
			widgetItemIds = table.concat(list3, ","),
		})
	end
end

return logWidgetLoaded