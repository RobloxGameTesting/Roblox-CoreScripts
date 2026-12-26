local UnifiedLogging = script:FindFirstAncestor("UnifiedLogging")
local parent = UnifiedLogging.Parent

local gameEntryUtils = require(UnifiedLogging.gameEntryUtils)

local flaggedMutedError = require(parent.Loggers).flaggedMutedError

return function(items, dict, p)
	local universeIds = {}
	local placeIds = {}

	for _, item in items do
		local entry = dict[item]

		if entry ~= nil then
			local fieldsFromGameEntry = gameEntryUtils.extractFieldsFromGameEntry(entry)

			table.insert(universeIds, fieldsFromGameEntry.universeId or "")
			table.insert(placeIds, fieldsFromGameEntry.placeId or "")
		else
			flaggedMutedError(
				"BuildGameMetadataFields",
				`Entry at index {item} was nil when building game metadata fields for collection {p}`
			)
		end
	end

	return {
		universeId_arr = table.concat(universeIds, ","),
		placeId_arr = table.concat(placeIds, ","),
	}
end