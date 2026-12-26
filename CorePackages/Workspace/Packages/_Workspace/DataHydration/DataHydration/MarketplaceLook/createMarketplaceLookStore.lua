local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent
local Promise = require(parent.Promise)

local createDataCache = require(DataHydration.createDataCache)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)
local MarketplaceLookStoreTypes = require(script.Parent.MarketplaceLookStoreTypes)
local createDataResolver = require(DataHydration.createDataResolver)
local FFlagDataHydrationAccountReset = require(parent.SharedFlags).FFlagDataHydrationAccountReset

local function createMarketplaceLookStore()
	local dataCache = createDataCache(
		nil,
		nil,
		if FFlagDataHydrationAccountReset then { observeLocalUser = false } else nil
	)

	local dataResolver = createDataResolver({
		cache = dataCache,
		fetchFn = function(_)
			return Promise.resolve({})
		end,
		keepCacheOnAccountReset = if FFlagDataHydrationAccountReset then true else nil,
	})

	return {
		getMarketplaceLookInfo = dataResolver.getCachedItem,
		getMarketplaceLookInfos = dataResolver.getCachedItems,
		updateMarketplaceLookInfo = dataCache.updateItem,
		updateMarketplaceLookInfos = dataCache.updateItems,

		clear = dataCache.clear,
		dispose = dataCache.dispose,
	}
end

return createMarketplaceLookStore