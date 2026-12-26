local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")
local parent = SduiCoreSystem.Parent
local FFlagSduiErrorPaths = require(parent.SharedFlags).FFlagSduiErrorPaths
local Cryo = require(parent.Cryo)
local UnifiedLogging = require(parent.UnifiedLogging)

local SduiBuilderTypes = require(SduiCoreSystem.SduiBuilderTypes)
local SduiComponentType = require(SduiCoreSystem.SduiComponentType)
local SduiConfigTypes = require(SduiCoreSystem.SduiConfigTypes)

local SduiErrors = require(SduiCoreSystem.SduiErrors)
local addSduiErrorContextFields = require(SduiCoreSystem.addSduiErrorContextFields)
local validateInterface = require(SduiCoreSystem.validateInterface)
local analyticsConstants = require(SduiCoreSystem.Analytics.analyticsConstants)

local FFlagSduiSkipFeedAnalyticsPosition = require(parent.SharedFlags).FFlagSduiSkipFeedAnalyticsPosition

local v = {}

local fn = if FFlagSduiSkipFeedAnalyticsPosition
	then function(dict)
		dict[analyticsConstants.DoesNotAdvanceStartRow] = nil
	end
	else nil

local v2 = {
	index = -1,
	id = "unknown",
	itemComponentType = "unknown",
}

local v3 = {
	collectionId = -1,
	contentType = "unknown",
	itemsPerRow = -1,
	collectionPosition = -1,
	totalNumberOfItems = -1,
	startRowNumber = -1,
	collectionComponentType = "unknown",
	refId = "unknown",
}

local function buildAndValidateCollectionAnalyticsData(
	p,
	p2,
	p3,
	p4,
	itemsPerRow: number,
	totalNumberOfItems: number,
	_: number?,
	name: string,
	startRowNumber: number?
)
	local joined = Cryo.Dictionary.join(p2 or v, p3 or v)
	if FFlagSduiSkipFeedAnalyticsPosition then
		fn(joined)
	end
	joined.collectionId = tonumber(joined.collectionId) or joined.collectionId
	joined.collectionPosition = tonumber(joined.collectionPosition)
	joined.itemsPerRow = itemsPerRow
	joined.startRowNumber = startRowNumber
	joined.totalNumberOfItems = totalNumberOfItems
	joined.collectionComponentType = p4
	local collectionAnalyticsDataInterface = UnifiedLogging.SduiAnalyticsTypes.CollectionAnalyticsDataInterface
	local success, message = validateInterface(joined, collectionAnalyticsDataInterface, true)
	if not success then
		p.dependencies.logger.reportError(SduiErrors.SduiErrorType.InvalidCollectionAnalyticsData, {
			componentType = p4,
			name = name,
			message = message,
		}, p.appPage)

		joined = Cryo.Dictionary.join(v3, joined)
	end
	return joined
end

local function buildAndValidateItemAnalyticsData(p, p2, p3, p4, name: string, callback, p5)
	local joined = Cryo.Dictionary.join(p3 or v, p2 or v, p4 or v)
	if FFlagSduiSkipFeedAnalyticsPosition then
		fn(joined)
	end

	local itemAnalyticsDataInterface = UnifiedLogging.SduiAnalyticsTypes.ItemAnalyticsDataInterface
	local success, message = validateInterface(joined, itemAnalyticsDataInterface, true)
	if not success then
		if callback then
			callback(message)
		else
			local v4 = {
				name = name,
				message = message,
			}
			if FFlagSduiErrorPaths then
				addSduiErrorContextFields(v4, p5)
			end
			p.dependencies.logger.reportError(
				SduiErrors.SduiErrorType.InvalidItemAnalyticsData,
				v4,
				p.appPage
			)
		end

		joined = Cryo.Dictionary.join(v2, joined)
	end
	return joined
end

return {
	buildAndValidateCollectionAnalyticsData = buildAndValidateCollectionAnalyticsData,
	buildAndValidateItemAnalyticsData = buildAndValidateItemAnalyticsData,
	DUMMY_COLLECTION_DATA = v3,
	DUMMY_ITEM_DATA = v2,
}