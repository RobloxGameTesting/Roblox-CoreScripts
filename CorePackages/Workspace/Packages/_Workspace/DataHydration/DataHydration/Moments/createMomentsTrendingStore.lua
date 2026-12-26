local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpService = game:GetService("HttpService")

local Promise = require(parent.Promise)
local HttpClient = require(parent.HttpClient)
local createDataCache = require(DataHydration.createDataCache)
local createDataResolver = require(DataHydration.createDataResolver)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)
local MomentsStoreTypes = require(script.Parent.MomentsStoreTypes)
local fetchTrendingMoments = require(script.Parent.Requests.fetchTrendingMoments)

local function paramsKey(momentsSessionId: string, cursor: string?): string -- 1 equivalent call inferred from this helper
	return HttpService:JSONEncode({
		momentsSessionId = momentsSessionId,
		hasCursor = cursor ~= nil,
		cursor = cursor or "",
	})
end

local function createMomentsTrendingStore(options)
	local options2 = options or {}
	local dict = {}
	local dataResolver = createDataResolver({
		cache = createDataCache(),
		supportsMultiGet = false,
		replaceItems = true,

		fetchFn = function(key: string, _)
			local entry = dict[key]
			if entry == nil then
				return Promise.reject(`Missing trending moments request params for {key}`)
			end
			return HttpClient.asPromise(
				fetchTrendingMoments(entry.momentsSessionId, entry.cursor, options2.network)
			)
		end,
	})

	local function setParams(momentsSessionId: string, cursor: string?) -- 3 equivalent calls inferred from this helper
		local paramsKey2 = paramsKey(momentsSessionId, cursor) -- inferred equivalent call
		dict[paramsKey2] = {
			momentsSessionId = momentsSessionId,
			cursor = cursor,
		}
		return paramsKey2
	end

	local function getCachedTrending(momentsSessionId: string, cursor: string?)
		return dataResolver.getCachedItem(setParams(momentsSessionId, cursor)) -- inferred equivalent call
	end

	local function fetchTrending(momentsSessionId: string, cursor: string?)
		return dataResolver.fetchItem(setParams(momentsSessionId, cursor)) -- inferred equivalent call
	end

	local function getAndFetchTrending(momentsSessionId: string, cursor: string?)
		return dataResolver.getAndFetchItem(setParams(momentsSessionId, cursor)) -- inferred equivalent call
	end

	local function getTrending(p: string, p2: string?, p3)
		return HttpClient.asPromise(fetchTrendingMoments(p, p2, options2.network, p3))
	end

	local function clear()
		dict = {}
		dataResolver.clear()
	end

	local function dispose()
		dict = {}
		dataResolver.dispose()
	end

	return {
		getTrending = getTrending,
		getCachedTrending = getCachedTrending,
		fetchTrending = fetchTrending,
		getAndFetchTrending = getAndFetchTrending,
		clear = clear,
		dispose = dispose,
	}
end

return createMomentsTrendingStore