local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Dash = require(parent.Dash)
local HttpClient = require(parent.HttpClient)
local FFlagLoadingScreenSharedUniverseId = require(parent.SharedFlags).FFlagLoadingScreenSharedUniverseId
local FFlagBuildExperienceMonetizationMultiKind = require(DataHydration.Flags.FFlagBuildExperienceMonetizationMultiKind)
local FFlagDataHydrationAccountResetGeneration = require(DataHydration.Flags.FFlagDataHydrationAccountResetGeneration)
local v = FFlagBuildExperienceMonetizationMultiKind or FFlagDataHydrationAccountResetGeneration

local createDataCache = require(DataHydration.createDataCache)
local createDataResolver = require(DataHydration.createDataResolver)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)

local fetchPlaceDetails = require(script.Parent.fetchPlaceDetails)
local PlaceDetailsStoreTypes = require(script.Parent.PlaceDetailsStoreTypes)

local function createPlaceDetailsStore(options)
	local options2 = options or {}
	local v2 = { network = options2.network, baseUrl = options2.baseUrl }

	local dataCache = createDataCache()
	local dataResolver = createDataResolver({
		cache = dataCache,
		replaceItems = true,
		requestBatchSize = 50,

		queueProcessDelaySec = options2.queueProcessDelaySec or 0.05,
		fetchFn = function(p)
			return fetchPlaceDetails(Dash.keys(p), v2):andThen(
				function(options)
					local options3 = options or {}
					local result = {}
					for _, option in options3 do
						if option and option.placeId then
							result[tostring(option.placeId)] = {
								universeId = if option.universeId then tostring(option.universeId) else nil,
								name = option.name,
							}
						end
					end
					return result
				end
			)
		end,
	})

	return {
		getPlaceDetails = dataResolver.getCachedItem,
		getAndFetchPlaceDetails = function(p: string)
			return (dataResolver.getAndFetchItem(p))
		end,
		updatePlaceDetails = function(key: string, p)
			dataCache.replaceItems({ [key] = p })
		end,
		clear = dataResolver.clear,
		dispose = dataResolver.dispose,
		getAccountResetGeneration =
			if FFlagLoadingScreenSharedUniverseId and v then dataResolver.getAccountResetGeneration else nil,
	}
end

return createPlaceDetailsStore