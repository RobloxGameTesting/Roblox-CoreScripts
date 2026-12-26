local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")
local parent = SduiCoreSystem.Parent
local UnifiedLogging = require(parent.UnifiedLogging)

local SduiCollectionAnalyticsBuilder = require(SduiCoreSystem.Analytics.SduiCollectionAnalyticsBuilder)
local SduiBuilderTypes = require(SduiCoreSystem.SduiBuilderTypes)
local SduiConfigTypes = require(SduiCoreSystem.SduiConfigTypes)
local SduiErrors = require(SduiCoreSystem.SduiErrors)

local function reportUnifiedLoggingAction(p, p2, data)
	local data2 = data.getCollectionData and data.getCollectionData() or nil

	local result = SduiCollectionAnalyticsBuilder.buildAndValidateItemAnalyticsData(
		p,
		data.analyticsData,
		data.ancestorAnalyticsData,
		nil,
		p2.actionType,
		function(_: string?)
			if data2 ~= nil then
				p.dependencies.logger.reportCounter(SduiErrors.SduiCounterName.LogActionInvalidItemData, {
					name = p2.actionType,
				})
			end
		end
	)
	assert(result, "itemAnalyticsData must exist")
	if not data2 then
		data2 = SduiCollectionAnalyticsBuilder.DUMMY_COLLECTION_DATA
	end
	assert(data2, "collectionAnalyticsData must exist")

	UnifiedLogging.SendItemActionEvent.sendFromServerDrivenUi(
		p.dependencies.eventIngest,
		result,
		result.itemPosition,
		data2,
		p.appPage,
		data2.collectionId,
		data2.contentType,
		data2.itemsPerRow,
		data2.collectionPosition,
		data2.totalNumberOfItems,
		nil,
		p2.actionType,
		p2.actionParams,
		data2.startRowNumber
	)
end

return reportUnifiedLoggingAction