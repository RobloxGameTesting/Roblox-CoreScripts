local DiscoveryUtils = script:FindFirstAncestor("DiscoveryUtils")
local DiscoveryClientAppStorage = require(DiscoveryUtils.DiscoveryClientAppStorage)
local DiscoveryEventErrorLogger = require(DiscoveryUtils.Telemetry.DiscoveryEventErrorLogger)

local text = game:DefineFastString(
	"LuaAppOmniRecommendationsTopicIdAndNumberOfItemsToCache",
	`{100_000_000}:20,{100000001}:20,{100000003}:20`
)

local function getTopicIdToNumCacheItems()
	local topicIdToNumCacheItems = {}
	local parts = string.split(text, ",")
	for _, text2 in parts do
		local parts2 = string.split(text2, ":")
		local number = tonumber(parts2[1])
		local cap = tonumber(parts2[2])
		if number and cap then
			topicIdToNumCacheItems[tostring(number)] = { cap = cap, count = 0 }
		end
	end
	return topicIdToNumCacheItems
end

local function cacheOmniRecommendationsData(data)
	assert(data.pageType, "pageType is required")
	assert(data.sorts, "sorts is required")
	assert(data.contentMetadata, "contentMetadata is required")
	assert(data.contentMetadata.Game, "contentMetadata.Game is required")

	task.spawn(function()
		local success, result = pcall(function()
			local dict = {}

			local parts = string.split(text, ",")
			for _, text2 in parts do
				local parts2 = string.split(text2, ":")
				local number = tonumber(parts2[1])
				local cap = tonumber(parts2[2])
				if number and cap then
					dict[number] = { cap = cap, count = 0 }
				end
			end

			local sorts = {}

			for _, sort in data.sorts do
				local entry = dict[sort.topicId]
				if entry == nil or sort.recommendationList == nil then
					continue
				end

				local clone = table.clone(sort)

				if entry.count >= entry.cap then
					continue
				end

				local recommendationList = {}
				for _, recommendation in sort.recommendationList do
					if entry.count >= entry.cap then
						break
					end

					table.insert(recommendationList, recommendation)
					entry.count += 1
				end
				clone.recommendationList = recommendationList

				table.insert(sorts, clone)
			end

			local Game = {}
			for _, sort in ipairs(sorts) do
				for _, recommendation in ipairs(sort.recommendationList) do
					if recommendation.contentType == "Game" then
						local contentId = tostring(recommendation.contentId)
						local entry = data.contentMetadata.Game[contentId]
						if entry then
							local clone = table.clone(entry)
							clone.playerCount = nil

							Game[contentId] = clone
						end
					end
				end
			end

			DiscoveryClientAppStorage.setJsonStorageData(DiscoveryClientAppStorage.CacheKey.HomeOmniFeedCache, {
				pageType = data.pageType,
				sorts = sorts,
				contentMetadata = { Game = Game },
			}, 2)
		end)

		if not success then
			DiscoveryEventErrorLogger.reportError("HomeOmniFeedCacheError", result)
		end
	end)
end

local function cacheSduiHomePageData(p: string)
	task.spawn(function()
		local success, result = pcall(function()
			DiscoveryClientAppStorage.setJsonStorageData(
				DiscoveryClientAppStorage.CacheKey.HomeOmniFeedCache,
				p,
				3
			)
		end)
		if not success then
			DiscoveryEventErrorLogger.reportError("HomeSduiFeedCacheError", result)
		end
	end)
end

local function getCachedSduiHomePageData()
	local jsonStorageData = DiscoveryClientAppStorage.getJsonStorageData(
		DiscoveryClientAppStorage.CacheKey.HomeOmniFeedCache,
		3
	)
	return if type(jsonStorageData) == "string" then jsonStorageData else nil
end

return {
	cacheOmniRecommendationsData = cacheOmniRecommendationsData,
	getTopicIdToNumCacheItems = getTopicIdToNumCacheItems,
	HOME_OMNI_FEED_CACHE_VERSION = 2,
	cacheSduiHomePageData = cacheSduiHomePageData,
	getCachedSduiHomePageData = getCachedSduiHomePageData,
	HOME_SDUI_FEED_CACHE_VERSION = 3,
}