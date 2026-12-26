local DataHydration = script:FindFirstAncestor("DataHydration")

local createDataCache = require(DataHydration.createDataCache)
local createDataResolver = require(DataHydration.createDataResolver)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)

local v = {}
local v2 = {}

local function createSingleEntityResolver(callback, p)
	local cache = p and p.cache or v
	local resolver = p and p.resolver or v2
	local dataCache = createDataCache(cache.ttlSeconds, cache.failedTtlSeconds, {
		ttlSecondsForItem = cache.ttlSecondsForItem,
	})
	local dataResolver = createDataResolver({
		cache = dataCache,
		supportsMultiGet = false,
		fetchFn = function(p: string, _)
			return callback(tonumber(p))
		end,
		queueProcessDelaySec = resolver.queueProcessDelaySec,
		requestTimeoutSec = resolver.requestTimeoutSec,
		replaceItems = resolver.replaceItems,
		logError = resolver.logError,
		onClear = resolver.onClear,
	})

	return {
		cache = dataCache,
		get = function(p)
			return dataResolver.getCachedItem(tostring(p))
		end,
		fetch = function(p)
			return dataResolver.fetchItem(tostring(p))
		end,
		refetch = function(p)
			return dataResolver.refetchItem(tostring(p))
		end,
		getAndFetch = function(p)
			return dataResolver.getAndFetchItem(tostring(p))
		end,
		update = function(p, p2)
			dataCache.updateItem(tostring(p), p2)
		end,
		getAccountResetGeneration = dataResolver.getAccountResetGeneration,
		clear = dataResolver.clear,
		dispose = dataResolver.dispose,
	}
end

return createSingleEntityResolver