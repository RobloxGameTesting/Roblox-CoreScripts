local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)

local createDataCache = require(DataHydration.createDataCache)
local createDataResolver = require(DataHydration.createDataResolver)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)

local fetchAdCampaigns = require(script.Parent.fetchAdCampaigns)
local AdCampaignsTypes = require(script.Parent.AdCampaignsTypes)

local function createAdCampaignsStore(options)
	local options2 = options or {}
	local v = { network = options2.network, baseUrl = options2.baseUrl }

	local dataCache = createDataCache(options2.ttlSeconds or 300)

	local dataResolver = createDataResolver({
		cache = dataCache,
		supportsMultiGet = false,
		replaceItems = true,

		fetchFn = function(_: string, _)
			return fetchAdCampaigns.fetchAdCampaigns(v)
		end,
	})

	return {
		getAdCampaigns = function()
			return dataResolver.getCachedItem("0")
		end,
		fetchAdCampaigns = function()
			return dataResolver.fetchItem("0")
		end,
		getAndFetchAdCampaigns = function()
			return dataResolver.getAndFetchItem("0")
		end,
		isAdCampaignsRequestInQueueOrInFlight = function()
			return dataResolver.isRequestInQueueOrInFlight("0")
		end,
		updateAdCampaigns = function(p)
			dataCache.replaceItem("0", p)
		end,
		clear = dataResolver.clear,
		dispose = dataResolver.dispose,
	}
end

return createAdCampaignsStore