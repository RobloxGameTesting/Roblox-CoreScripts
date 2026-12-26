local DataHydration = script:FindFirstAncestor("DataHydration")

local MomentsStoreTypes = require(DataHydration.Moments.MomentsStoreTypes)

local function extractShareInfo(item) -- 1 equivalent call inferred from this helper
	local stats = item.stats
	if stats == nil or type(stats.shareCount) ~= "number" then
		return nil
	end

	return {
		shareCount = math.max(stats.shareCount, 0),
		hasShared = false,
	}
end

local function extractShareInfoByMomentId(items)
	local shareInfosByEntityId = {}

	if items == nil then
		return shareInfosByEntityId
	end

	for _, item in items do
		local entityId = item.entityId or item.id
		if entityId ~= nil then
			local shareInfo = extractShareInfo(item) -- inferred equivalent call
			if shareInfo ~= nil then
				shareInfosByEntityId[entityId] = shareInfo
			end
		end
	end

	return shareInfosByEntityId
end

return extractShareInfoByMomentId