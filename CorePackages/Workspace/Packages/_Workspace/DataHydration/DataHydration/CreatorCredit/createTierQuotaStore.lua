local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)

local createDataCache = require(DataHydration.createDataCache)
local createDataResolver = require(DataHydration.createDataResolver)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)
local responseDecoders = require(script.Parent.responseDecoders)
local types = require(script.Parent.types)

local dict = { default = "MODEL_TIER_DEFAULT", advanced = "MODEL_TIER_ADVANCED" }

local function createTierQuotaStore(data)
	local dataCache = createDataCache(data.ttlSeconds, data.ttlSeconds)
	local v = {}
	local flag = false
	local text = string.find(data.quotaSummaryUrl, "?", 1, true) and "&" or "?"
	local dataResolver = createDataResolver({
		cache = dataCache,
		supportsMultiGet = false,
		replaceItems = true,
		ignoreResponsesAfterTimeout = true,
		onBeforeClear = function()
			v = {}
		end,
		fetchFn = function(text2: string)
			local match, match2 = string.match(text2, "^([^:]+):([^:]+)$")
			return HttpClient.asPromise(HttpClient.fetch({
				method = "GET",
				url = `{data.quotaSummaryUrl}{text}product={match}&modelTier={dict[match2]}`,
				analyticsKey = "creator-credit.get-quota-summary",
				network = data.network,
				decode = responseDecoders.decodeTierQuotaSummary,
			}))
		end,
	})

	local function getKey(kind, key): string -- 3 equivalent calls inferred from this helper
		assert(not flag, "Creator Credit tier store is disposed")
		assert(kind == "PRODUCT_BUILD" or kind == "PRODUCT_BUILD_IN_STUDIO", "Invalid quota product")
		assert(dict[key] ~= nil, "Invalid model tier")
		return `{kind}:{key}`
	end

	local function getTierQuotaSummary(a, b)
		local key = getKey(a, b) -- inferred equivalent call
		if data.getLocalPlayerUserId() == nil then
			return dataResolver.getCachedItem(key)
		end
		v[key] = true
		return dataResolver.getAndFetchItem(key)
	end

	local function getTierQuotaSummarySignals(a, b)
		return dataResolver.getCachedItem(getKey(a, b)) -- inferred equivalent call
	end

	local function refreshTierQuotaSummary(a, b)
		local key = getKey(a, b) -- inferred equivalent call
		if data.getLocalPlayerUserId() == nil then
			return dataResolver.getCachedItem(key)
		end
		v[key] = true
		return dataResolver.fetchItem(key)
	end

	local function invalidate()
		local v2 = v
		dataResolver.clear()
		if data.getLocalPlayerUserId() ~= nil then
			v = v2
			for k in v2 do
				dataResolver.fetchItem(k)
			end
		end
	end

	local function dispose()
		if flag then
			return
		end
		flag = true
		dataResolver.dispose()
	end

	return {
		getTierQuotaSummary = getTierQuotaSummary,
		getTierQuotaSummarySignals = getTierQuotaSummarySignals,
		refreshTierQuotaSummary = refreshTierQuotaSummary,
		invalidate = invalidate,
		clear = dataResolver.clear,
		dispose = dispose,
	}
end

return createTierQuotaStore