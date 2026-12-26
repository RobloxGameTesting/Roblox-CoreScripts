local DataHydration = script:FindFirstAncestor("DataHydration")

local createDataCache = require(DataHydration.createDataCache)
local createDataResolver = require(DataHydration.createDataResolver)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)

local fetchAdCampaignToolCallStatus = require(script.Parent.fetchAdCampaignToolCallStatus)
local AdCampaignToolCallStatusStoreTypes = require(script.Parent.AdCampaignToolCallStatusStoreTypes)

local function cacheKey(p: number, p2: string): string -- 3 equivalent calls inferred from this helper
	return tostring(p) .. ":" .. p2
end

local function parseCacheKey(text: string): (number?, string) -- 1 equivalent call inferred from this helper
	local start = string.find(text, ":", 1, true)
	assert(start ~= nil, "Invalid ad campaign tool-call status cache key")
	local number = tonumber(string.sub(text, 1, start - 1))
	local text2 = string.sub(text, start + 1)
	assert(number ~= nil and number > 0 and text2 ~= "", "Invalid ad campaign tool-call status cache key")
	return number, text2
end

local function createAdCampaignToolCallStatusStore(options)
	local options2 = options or {}
	local fetchToolCallStatus = options2.fetchToolCallStatus or fetchAdCampaignToolCallStatus

	local dataResolver = createDataResolver({
		cache = createDataCache(options2.ttlSeconds or 300),
		supportsMultiGet = false,
		replaceItems = true,

		fetchFn = function(text: string, _)
			local cacheKey2, text2 = parseCacheKey(text) -- inferred equivalent call
			return fetchToolCallStatus(text2, cacheKey2)
		end,
	})

	return {
		getToolCallStatus = function(a, b)
			return dataResolver.getCachedItem(cacheKey(a, b)) -- inferred equivalent call
		end,
		fetchToolCallStatus = function(a, b)
			return dataResolver.fetchItem(cacheKey(a, b)) -- inferred equivalent call
		end,
		getAndFetchToolCallStatus = function(a, b)
			return dataResolver.getAndFetchItem(cacheKey(a, b)) -- inferred equivalent call
		end,
		clear = dataResolver.clear,
		dispose = dataResolver.dispose,
	}
end

return createAdCampaignToolCallStatusStore