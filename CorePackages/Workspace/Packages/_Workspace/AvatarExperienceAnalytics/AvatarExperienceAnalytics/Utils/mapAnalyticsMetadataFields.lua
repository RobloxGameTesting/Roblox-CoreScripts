local AvatarExperienceAnalytics = script:FindFirstAncestor("AvatarExperienceAnalytics")
local parent = AvatarExperienceAnalytics.Parent

local FFlagAXUnifiedEventStrictPayloads = require(parent.AvatarExperienceFlags).FFlagAXUnifiedEventStrictPayloads
local UnifiedEventEnums = require(parent.UnifiedEventEnums)

local list = {
	{ protoKey = "sort", aliases = { "sortEnumValue" } },
	{ protoKey = "filterSalesType", aliases = { "filterSalesTypeEnumValue" } },

	{ protoKey = "filterCreators", aliases = { "filterCreatorsType", "filterCreatorsTypeEnumValue" } },
	{ protoKey = "filterPrice", aliases = { "filterPriceEnumValue" } },
	{ protoKey = "filterUnavailableItems", aliases = { "filterUnavailableItemsEnumValue" } },
}

local aliasSet = {}
for _, item in list do
	for _, alias in item.aliases do
		aliasSet[alias] = true
	end
end

local function mapAnalyticsMetadataFields(items, flag: boolean?)
	local result = {}
	if items == nil then
		return result
	end

	for k, item in items do
		if FFlagAXUnifiedEventStrictPayloads and flag and aliasSet[k] then
			result[k] = item
		end
		if not aliasSet[k] then
			result[k] = item
		end
	end

	for _, item in list do
		if result[item.protoKey] == nil then
			for _, alias in item.aliases do
				if items[alias] ~= nil then
					result[item.protoKey] = items[alias]
					break
				end
			end
		end
	end

	return result
end

return mapAnalyticsMetadataFields