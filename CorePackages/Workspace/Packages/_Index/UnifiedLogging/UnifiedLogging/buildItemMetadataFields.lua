local UnifiedLogging = script:FindFirstAncestor("UnifiedLogging")
local parent = UnifiedLogging.Parent

local DiscoveryEventErrorLogger = require(parent.DiscoveryUtils).DiscoveryEventErrorLogger

local FFlagUnifiedLoggingCoerceMetadataFieldValues = require(parent.SharedFlags).FFlagUnifiedLoggingCoerceMetadataFieldValues

local set = {
	collectionId = true,
	collectionPosition = true,
	contentType = true,
	id = true,
	itemPosition = true,
	itemsPerRow = true,
	rowNumber = true,
	totalNumberOfItems = true,
}
local function shouldIgnoreKey(key: string) -- 1 equivalent call inferred from this helper
	return set[key]
end

local function buildItemMetadataFields(entryIndexes, byEntryIndex, collectionId)
	local valuesByKey = {}

	for k, entryIndex in entryIndexes do
		local v = byEntryIndex and byEntryIndex[entryIndex] or nil

		if v ~= nil then
			for k2, v2 in v do
				if shouldIgnoreKey(k2) then -- inferred equivalent call
					continue
				end
				if valuesByKey[k2] == nil then
					valuesByKey[k2] = {}
				end
				local value = valuesByKey[k2]
				if FFlagUnifiedLoggingCoerceMetadataFieldValues then
					value[k] = tostring(v2)
				else
					value[k] = v2
				end
			end
		else
			DiscoveryEventErrorLogger.reportError(
				"buildMetadataFields",
				"Entry was nil when building item metadataFields for collection",
				{ entryIndex = entryIndex, collectionId = collectionId }
			)
		end
	end

	for k, _ in valuesByKey do
		for i = 1, #entryIndexes do
			if valuesByKey[k][i] == nil then
				valuesByKey[k][i] = ""
			end
		end
	end

	local texts = {}
	for k, list in valuesByKey do
		texts[`{k}_arr`] = table.concat(list, ",")
	end
	return texts
end

return buildItemMetadataFields