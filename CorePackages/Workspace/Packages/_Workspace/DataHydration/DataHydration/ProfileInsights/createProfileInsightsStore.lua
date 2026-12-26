local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Cryo = require(parent.Cryo)
local createDataCache = require(DataHydration.createDataCache)
local createDataResolver = require(DataHydration.createDataResolver)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)
local ProfileInsightsModel = require(parent.ProfileInsights).ProfileInsightsModel

local MultiGetProfileInsights = require(script.Parent.Requests.MultiGetProfileInsights)
local ProfileInsightsStoreTypes = require(script.Parent.ProfileInsightsStoreTypes)

local FFlagProfileInsightsKeyByRankingStrategy = require(parent.SharedFlags).FFlagProfileInsightsKeyByRankingStrategy

local queueProcessDelaySec = game:DefineFastInt("ProfileInsightsStoreProcessDelaySec", 0)

local function createInsightBucket()
	local pendingFetchOptions = {}
	local dataResolver = createDataResolver({
		cache = createDataCache(),

		queueProcessDelaySec = queueProcessDelaySec,
		replaceItems = true,

		onClear = function()
			table.clear(pendingFetchOptions)
		end,
		fetchFn = function(p)
			local userIds = Cryo.Dictionary.keys(p)

			local rankingStrategy
			local count
			for _, userId in userIds do
				local pendingFetchOption = pendingFetchOptions[userId]
				if pendingFetchOption then
					if rankingStrategy == nil then
						rankingStrategy = pendingFetchOption.rankingStrategy
					end
					if count == nil then
						count = pendingFetchOption.count
					end
					pendingFetchOptions[userId] = nil
				end
			end

			local v = {
				userIds = userIds,
				count = count,
				rankingStrategy = rankingStrategy,
			}
			return MultiGetProfileInsights(v):andThen(function(p)
				local profileInsightsList = ProfileInsightsModel.createProfileInsightsList(if p then p.userInsights else nil)

				local result = {}
				for _, targetUserId in userIds do
					result[targetUserId] = {
						targetUserId = targetUserId,
						isOfflineFrequents = false,
						mutualFriends = {},
					}
				end
				for _, profileInsight in profileInsightsList do
					if result[profileInsight.targetUserId] ~= nil then
						result[profileInsight.targetUserId] = profileInsight
					end
				end

				return result
			end)
		end,
	})

	return {
		resolver = dataResolver,
		pendingFetchOptions = pendingFetchOptions,
	}
end

local function createProfileInsightsStoreKeyedByRankingStrategy()
	local buckets = {}

	local function getBucket(rankingStrategy: string?) -- 1 equivalent call inferred from this helper
		local rankingStrategy2 = rankingStrategy or ""
		local bucket = buckets[rankingStrategy2]
		if bucket == nil then
			bucket = createInsightBucket()
			buckets[rankingStrategy2] = bucket
		end
		return bucket
	end

	local function GetProfileInsight(key, data)
		local bucket = getBucket(if data then data.rankingStrategy else nil) -- inferred equivalent call
		if data and data.skipFetch then
			return bucket.resolver.getCachedItem(key)
		end
		if data then
			bucket.pendingFetchOptions[key] = {
				rankingStrategy = data.rankingStrategy,
				count = data.count,
			}
		end
		return bucket.resolver.getAndFetchItem(key)
	end

	return {
		GetProfileInsight = GetProfileInsight,
		clear = function()
			for _, bucket in buckets do
				bucket.resolver.clear()
			end
		end,
		dispose = function()
			for _, bucket in buckets do
				bucket.resolver.dispose()
			end
		end,
	}
end

local function createProfileInsightsStore()
	local dataCache = createDataCache()

	local dict = {}

	local dataResolver = createDataResolver({
		cache = dataCache,
		queueProcessDelaySec = queueProcessDelaySec,
		fetchFn = function(p)
			local userIds = Cryo.Dictionary.keys(p)

			local rankingStrategy
			local count
			for _, userId in userIds do
				local entry = dict[userId]
				if entry then
					if rankingStrategy == nil then
						rankingStrategy = entry.rankingStrategy
					end
					if count == nil then
						count = entry.count
					end
					dict[userId] = nil
				end
			end

			local v = {
				userIds = userIds,
				count = count,
				rankingStrategy = rankingStrategy,
			}
			return MultiGetProfileInsights(v):andThen(function(p)
				local profileInsightsList = ProfileInsightsModel.createProfileInsightsList(if p then p.userInsights else nil)

				local result = {}
				for _, targetUserId in userIds do
					result[targetUserId] = {
						targetUserId = targetUserId,
						isOfflineFrequents = false,
						mutualFriends = {},
					}
				end
				for _, profileInsight in profileInsightsList do
					if result[profileInsight.targetUserId] ~= nil then
						result[profileInsight.targetUserId] = profileInsight
					end
				end

				return result
			end)
		end,
	})

	local function GetProfileInsight(key, data)
		if data and data.skipFetch then
			return dataResolver.getCachedItem(key)
		end
		if data then
			dict[key] = {
				rankingStrategy = data.rankingStrategy,
				count = data.count,
			}
		end
		return dataResolver.getAndFetchItem(key)
	end

	return {
		GetProfileInsight = GetProfileInsight,
		clear = dataCache.clear,
		dispose = dataCache.dispose,
	}
end

if FFlagProfileInsightsKeyByRankingStrategy then
	return createProfileInsightsStoreKeyedByRankingStrategy
end

return createProfileInsightsStore