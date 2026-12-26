local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")
local parent = SduiCoreSystem.Parent
local UnifiedLogging = require(parent.UnifiedLogging)

local SduiCollectionAnalyticsBuilder = require(SduiCoreSystem.Analytics.SduiCollectionAnalyticsBuilder)
local SduiBuilderTypes = require(SduiCoreSystem.SduiBuilderTypes)
local SduiConfigTypes = require(SduiCoreSystem.SduiConfigTypes)
local SduiErrors = require(SduiCoreSystem.SduiErrors)
local getSduiImpressionHandlerRegistry = require(SduiCoreSystem.getSduiImpressionHandlerRegistry)
local SduiImpressionEventType = require(SduiCoreSystem.SduiImpressionEventType)

local function reportUnifiedLoggingImpressions(p, p2, p3, data, p4: number?, p5: string?, flag: boolean?, p6: string?)
	if not data then
		p.dependencies.logger.reportError(
			SduiErrors.SduiErrorType.LogImpressionsMissingCollectionData,
			{},
			p.appPage
		)
	end
	data = data or SduiCollectionAnalyticsBuilder.DUMMY_COLLECTION_DATA
	assert(data, "collectionAnalyticsData must exist")

	local impressionHandlerConfig
	if p5 then
		impressionHandlerConfig = getSduiImpressionHandlerRegistry().getImpressionHandlerConfig(p5)

		if impressionHandlerConfig then
			if impressionHandlerConfig.handler then
				impressionHandlerConfig.handler(
					p,
					p2,
					p3,
					data,
					p4,
					p6
				)
			end
		else
			UnifiedLogging.SendItemImpressions.sendFromServerDrivenUi(
				p.dependencies.eventIngest,
				p2,
				p3,
				data,
				p.appPage,
				data.collectionId,
				data.contentType,
				data.itemsPerRow,
				data.collectionPosition,
				p4,
				p5
			)
		end
	end

	if flag ~= nil then
		if flag then
			return
		end
	elseif impressionHandlerConfig and impressionHandlerConfig.skipItemImpressionsLog then
		return
	end

	UnifiedLogging.SendItemImpressions.sendFromServerDrivenUi(
		p.dependencies.eventIngest,
		p2,
		p3,
		data,
		p.appPage,
		data.collectionId,
		data.contentType,
		data.itemsPerRow,
		data.collectionPosition,
		p4
	)
end

return reportUnifiedLoggingImpressions