local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)

local createDataCache = require(DataHydration.createDataCache)
local createDataResolver = require(DataHydration.createDataResolver)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)

local fetchCampaignStats = require(script.Parent.fetchCampaignStats)
local CampaignStatsTypes = require(script.Parent.CampaignStatsTypes)

local function createCampaignStatsStore(options)
	local options2 = options or {}
	local v = { network = options2.network, baseUrl = options2.baseUrl, nowMs = options2.nowMs }

	local dataCache = createDataCache(options2.ttlSeconds or 300)

	local dataResolver = createDataResolver({
		cache = dataCache,
		supportsMultiGet = false,
		replaceItems = true,

		fetchFn = function(p: string, _)
			local number = tonumber(p)
			return fetchCampaignStats.fetchCampaignStats(number, v)
		end,
	})

	return {
		getCampaignStats = function(p: number)
			return dataResolver.getCachedItem(tostring(p))
		end,
		fetchCampaignStats = function(p: number)
			return dataResolver.fetchItem(tostring(p))
		end,
		getAndFetchCampaignStats = function(p: number, callback)
			return dataResolver.getAndFetchItem(tostring(p), callback)
		end,
		isCampaignStatsRequestInQueueOrInFlight = function(p: number)
			return dataResolver.isRequestInQueueOrInFlight(tostring(p))
		end,
		updateCampaignStats = function(p: number, byCampaign)
			dataCache.replaceItem(tostring(p), {
				byCampaign = byCampaign,
				failedMetrics = {
					plays = false,
					adClicks = false,
					adViews = false,
					playtimeSeconds = false,
				},
			})
		end,
		clear = dataResolver.clear,
		dispose = dataResolver.dispose,
	}
end

return createCampaignStatsStore